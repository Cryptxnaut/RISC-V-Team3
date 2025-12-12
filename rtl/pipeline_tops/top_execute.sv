module top_execute #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WRITE_WIDTH = 5

)(
    input logic clk,
    input logic rst,
    input logic RegWriteE,
    input logic [1:0] ResultSrcE,
    input logic MemWriteE,
    input logic JumpE,
    input logic BranchE,
    input logic BranchIsNE_E,          // 1 = BNE, 0 = BEQ
    input logic JalrE,
    input logic [2:0] ALUControlE,
    input logic ALUSrcE,
    input logic [1:0] ALUOp1SrcE,
    input logic [2:0] funct3E,
    input logic [DATA_WIDTH-1:0] RD1E,
    input logic [DATA_WIDTH-1:0] RD2E,
    input logic [DATA_WIDTH-1:0] PCE,
    input logic [4:0] Rs1E,
    input logic [4:0] Rs2E,
    input logic [4:0] RdE,  //fixed name typo
    input logic [DATA_WIDTH-1:0] ImmExtE,
    input logic [DATA_WIDTH-1:0] PCPlus4E,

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
    output logic [2:0] funct3M,
    output logic [DATA_WIDTH-1:0] PCTargetE,
    output logic ResultSrcE_isLoad,  //added in as input to hazard unit
    output logic PCSrcE  //changed from ZeroE

);
    logic [DATA_WIDTH-1:0] SrcAE_fwd;
    FwdA_mux #(
        .DATA_WIDTH(DATA_WIDTH)
    ) FwdA_mux_inst(
        .RD1E(RD1E),
        .ResultW(ResultW),
        .ALUResultM(ALUResultM_E),
        .ForwardAE(ForwardAE),
        .SrcAE(SrcAE_fwd)
    );

    //ALUOp1Src mux: 00=RS1 (forwarded), 01=PC, 10=0
    logic [DATA_WIDTH-1:0] SrcAE;
    always_comb begin
        case(ALUOp1SrcE)
            2'b00:   SrcAE = SrcAE_fwd;  // RS1 (normal, with forwarding)
            2'b01:   SrcAE = PCE;        // PC (for AUIPC)
            2'b10:   SrcAE = 32'b0;      // 0 (for LUI)
            default: SrcAE = SrcAE_fwd;
        endcase
    end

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


    // PC target for JAL + branches (PC + Imm)
    logic [DATA_WIDTH-1:0] PCTargetNonJalrE;
    pc_target #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_target_inst(
        .SignImm(ImmExtE),
        .PC(PCE),
        .PCTarget(PCTargetNonJalrE)
    );

    // PCTarget calculation: 
    // For JALR (ALUSrcE=1 & JumpE=1): use ALU result (rs1 + imm) with LSB cleared
    // For JAL (ALUSrcE=0 & JumpE=1): use PC + ImmExt  
    // For branches: use PC + ImmExt
    assign PCTargetE = (ALUSrcE & JumpE) ? (ALUResultE & ~32'h1) : PCTargetNonJalrE;

    logic ZeroE;
    logic [DATA_WIDTH-1:0] ALUResultE;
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
        .RegWriteE(RegWriteE),
        .ResultSrcE(ResultSrcE),
        .MemWriteE(MemWriteE),
        .ALUResultE(ALUResultE),
        .WriteDataE(WriteDataE),
        .RdE(RdE),
        .PCPlus4E(PCPlus4E),
        .funct3E(funct3E),

        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .MemWriteM(MemWriteM),
        .ALUResultM(ALUResultM_M),
        .WriteDataM(WriteDataM),
        .RdM(RdM),
        .PCPlus4M(PCPlus4M),
        .funct3M(funct3M)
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

endmodule
