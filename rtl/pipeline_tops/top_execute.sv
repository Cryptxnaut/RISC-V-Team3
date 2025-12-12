module top_execute #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WRITE_WIDTH = 5

)(
    input logic clk,
    input logic rst,
    input logic StallM, //stall signal for M stage
    input logic StallD, //stall signal for D stage (passed for E_M enable)
    input logic RegWriteE,
    input logic [1:0] ResultSrcE,
    input logic MemWriteE,
    input logic JumpE,
    input logic BranchE,
    input logic BranchIsNE_E,          // 1 = BNE, 0 = BEQ
    input logic [2:0] ALUControlE,
    input logic ALUSrcE,
    input logic [3:0] ByteEnE,
    input logic [DATA_WIDTH-1:0] RD1E,
    input logic [DATA_WIDTH-1:0] RD2E,
    input logic [DATA_WIDTH-1:0] PCE,
    input logic [4:0] Rs1E,
    input logic [4:0] Rs2E,
    input logic [4:0] RdE,  //fixed name typo
    input logic [DATA_WIDTH-1:0] ImmExtE,
    input logic [DATA_WIDTH-1:0] PCPlus4E,
    input logic predict_taken_E,

    input logic [1:0] ForwardAE,
    input logic [1:0] ForwardBE,
    input logic [DATA_WIDTH-1:0] ResultW, //changed bit length
    input logic [ADDRESS_WIDTH-1:0] ALUResultM_E, //changed bit length

    output logic [4:0] Rs1E_hu,
    output logic [4:0] Rs2E_hu,
    output logic [4:0] RdE_hu,  //added missing output

    output logic RegWriteM,
    output logic [1:0] ResultSrcM,
    output logic MemWriteM,
    output logic [ADDRESS_WIDTH-1:0] ALUResultM_M,  //changed bit length
    output logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [WRITE_WIDTH-1:0] RdM,
    output logic [DATA_WIDTH-1:0] PCPlus4M,
    output logic [3:0] ByteEnM,
    output logic [DATA_WIDTH-1:0] PCTargetE,
    output logic ResultSrcE_isLoad,  //added in as input to hazard unit
    output logic PCSrcE,  //changed from ZeroE
    
    //branch prediction outputs
    output logic branch_mispredicted_E,
    output logic is_branch_E,
    output logic branch_taken_E,
    output logic branch_resolved_E,
    output logic [DATA_WIDTH-1:0] PC_E_out

);
    logic [DATA_WIDTH-1:0] SrcAE;
    FwdA_mux #(
        .DATA_WIDTH(DATA_WIDTH)
    ) FwdA_mux_inst(
        .RD1E(RD1E),
        .ResultW(ResultW),
        .ALUResultM(ALUResultM_E),
        .ForwardAE(ForwardAE),
        .SrcAE(SrcAE)
    );

    logic [DATA_WIDTH-1:0] WriteDataE;
    FwdB_mux #(
        .DATA_WIDTH(DATA_WIDTH)
    ) FwdB_mux_inst(
        .RD2E(RD2E),
        .ResultW(ResultW),
        .ALUResultM(ALUResultM_E),
        .ForwardBE(ForwardBE),
        .WriteDataE(WriteDataE)
    );

    logic [DATA_WIDTH-1:0] SrcBE;
    alusrc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alusrc_inst(
        .WriteDataE(WriteDataE),
        .ImmExtE(ImmExtE),
        .ALUSrcE(ALUSrcE),
        .SrcBE(SrcBE)
    );

    //PCTarget calculation: 
    //For JALR (ALUSrcE=1 & JumpE=1): use ALU result
    //For JAL (ALUSrcE=0 & JumpE=1): use PC + ImmExt
    //For branches: use PC + ImmExt
    logic [DATA_WIDTH-1:0] PCTarget_temp;
    PCTarget #(
        .DATA_WIDTH(DATA_WIDTH)
    ) PCTarget_inst(
        .SignImm(ImmExtE),
        .PC(PCE),
        .PCTarget(PCTarget_temp)
    );
    
    //Select between PC+Imm and ALU result for JALR
    assign PCTargetE = (ALUSrcE & JumpE) ? (ALUResultE & ~32'h1) : PCTarget_temp;

    logic ZeroE;
    logic [DATA_WIDTH-1:0] ALUResultE;
    
    //debug loads to x28 and x29
    integer cycle_num = 0;
    always @(posedge clk) begin
        if (cycle_num < 50) begin
            if(RegWriteE) begin
                $display("[CYC%02d E] Rd=x%d ALURes=0x%h", cycle_num, RdE, ALUResultE);
            end
        end
        cycle_num <= cycle_num + 1;
    end
    
    alu #(
        .DATA_WIDTH(DATA_WIDTH),
        .CONTROL_WIDTH(3)
    ) alu_inst(
        .SrcAE(SrcAE),
        .SrcBE(SrcBE),
        .ALUControlE(ALUControlE),
        .ALUResultE(ALUResultE),
        .ZeroE(ZeroE)
    );

    E_M #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .WRITE_WIDTH(WRITE_WIDTH)
    ) E_M_inst(
        .clk(clk),
        .rst(rst),
        .en(~StallM), //advance when Memory not stalled
        .RegWriteE(RegWriteE),
        .ResultSrcE(ResultSrcE),
        .MemWriteE(MemWriteE),
        .ALUResultE(ALUResultE),
        .WriteDataE(WriteDataE),
        .RdE(RdE),
        .PCPlus4E(PCPlus4E),
        .ByteEnE(ByteEnE),

        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .MemWriteM(MemWriteM),
        .ALUResultM(ALUResultM_M),
        .WriteDataM(WriteDataM),
        .RdM(RdM),
        .PCPlus4M(PCPlus4M),
        .ByteEnM(ByteEnM)
    );

    assign Rs1E_hu = Rs1E;
    assign Rs2E_hu = Rs2E;
    assign RdE_hu  = RdE;
    assign ResultSrcE_isLoad = ResultSrcE[0];  //added this in

    //PCSrcE logic + BEQ and BNE handling
    // If BranchIsNE_E = 0 -> BEQ: take when ZeroE == 1
    // If BranchIsNE_E = 1 -> BNE: take when ZeroE == 0
    logic branchTakenE;
    assign branchTakenE = BranchIsNE_E ? ~ZeroE : ZeroE;

    assign PCSrcE = JumpE || (branchTakenE && BranchE);
    
    // Branch prediction signals for predictor update
    assign is_branch_E = BranchE;
    assign branch_taken_E = branchTakenE;
    assign branch_resolved_E = BranchE || JumpE;  //update on branches and jumps
    assign PC_E_out = PCE;
    
    //misprediction detection: actual outcome differs from prediction
    //for branches: check if we predicted correctly
    //for jumps: always considered taken so check against prediction
    assign branch_mispredicted_E = (BranchE && (branchTakenE != predict_taken_E)) ||
                                   (JumpE && !predict_taken_E);

    // Track iteration count and detailed logging
    logic [31:0] bne_count;
    initial bne_count = 0;
    
    always @(posedge clk) begin
        // Count every BNE execution
        if (BranchE && BranchIsNE_E && PCE == 32'h50) begin
            bne_count <= bne_count + 1;
            
            // Log when approaching the critical value
            if (SrcAE >= 32'd195 && SrcAE <= 32'd205) begin
                $display("[BNE #%0d] SrcA=%0d SrcB=%0d ZeroE=%b branchTaken=%b PCSrcE=%b", 
                         bne_count, SrcAE, SrcBE, ZeroE, branchTakenE, PCSrcE);
            end
            
            // Detailed logging when we hit the exit condition
            if (SrcAE == 32'd200 && SrcBE == 32'd200) begin
                $display("\n========== BNE EXIT #%0d at PC=0x%h ==========", bne_count, PCE);
                $display("SrcA (t1) = %0d", SrcAE);
                $display("SrcB (a4) = %0d", SrcBE);
                $display("ZeroE = %b (should be 1)", ZeroE);
                $display("branchTakenE = %b (should be 0)", branchTakenE);
                $display("PCSrcE = %b (should be 0)", PCSrcE);
                $display("=====================================\n");
            end
        end
        
        // Log what happens right after a BNE exit
        if (bne_count > 0 && JumpE && PCE == 32'h54) begin
            $display("[RET] Executing return from build, target=%h", PCTargetE);
        end
    end

endmodule

