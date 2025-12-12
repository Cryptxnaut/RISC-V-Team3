module top_top #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH    = 32
) (
    input  logic                  clk,
    input  logic                  rst,
    output logic [DATA_WIDTH-1:0] a0
);


    // Fetch / Decode side
    logic [DATA_WIDTH-1:0]  PCTargetE;
    logic                   StallF, StallD, StallE, StallM;
    logic                   FlushD;
    logic [ADDRESS_WIDTH-1:0] InstrD;
    logic [DATA_WIDTH-1:0]    PCD;
    logic [DATA_WIDTH-1:0]    PCPlus4D;
    
    //branch prediction signals
    logic                   predict_taken_F;   //prediction from predictor
    logic                   predict_taken_D;   //prediction passed to decode
    logic                   predict_taken_E;   //prediction in execute for comparison


    // Decode / Execute side
    logic                   FlushE;
    logic [4:0]             Rs1D, Rs2D, RdD;
    logic [4:0]             Rs1E, Rs2E, RdE;
    logic [DATA_WIDTH-1:0]  RD1E, RD2E;
    logic [DATA_WIDTH-1:0]  PCE;
    logic [DATA_WIDTH-1:0]  ImmExtE;
    logic [DATA_WIDTH-1:0]  PCPlus4E;
    logic                   RegWriteE;
    logic [1:0]             ResultSrcE;
    logic                   MemWriteE;
    logic                   JumpE, BranchE;
    logic                   BranchIsNE_E;
    logic                   JumpD, BranchD;  // Decode stage signals for hazard unit
    logic [2:0]             ALUControlE;
    logic                   ALUSrcE;
    logic [3:0]             ByteEnE;
    logic                   branch_mispredicted_E;  //misprediction detected


    // Execute / Memory side + hazard
    logic [1:0]             ForwardAE, ForwardBE;
    logic [ADDRESS_WIDTH-1:0] ALUResultM_E;
    logic [4:0]             Rs1E_hu, Rs2E_hu, RdE_hu;
    logic                   RegWriteM;
    logic [1:0]             ResultSrcM;
    logic                   MemWriteM;
    logic [ADDRESS_WIDTH-1:0] ALUResultM_M;
    logic [DATA_WIDTH-1:0]  WriteDataM;
    logic [4:0]             RdM;
    logic [DATA_WIDTH-1:0]  PCPlus4M;
    logic [3:0]             ByteEnM;
    logic                   ResultSrcE_isLoad;
    logic                   PCSrcE;
    
    //branch prediction signals between stages
    logic                   is_branch_E;
    logic                   branch_taken_E;
    logic                   branch_resolved_E;
    logic [DATA_WIDTH-1:0]  PC_E_out;

    //Cache/mem status signals
    logic MemEnableM;
    logic MemReadyM;
    logic CacheHitM;


    // Memory / Writeback side + hazard
    logic [DATA_WIDTH-1:0]  ALUResultW;
    logic [DATA_WIDTH-1:0]  ReadDataW;
    logic [4:0]             RdW;
    logic [DATA_WIDTH-1:0]  PCPlus4W;
    logic                   RegWriteW;
    logic [1:0]             ResultSrcW;
    logic [4:0]             RdM_hu;
    logic                   RegWriteM_hu;


    // Writeback outputs back to decode + hazard
    logic                   RegWriteW_out;
    logic [4:0]             RdW_out;
    logic [DATA_WIDTH-1:0]  ResultW;

    //memory enable signal
    assign MemEnableM = MemWriteM | ResultSrcM[0];


    // Fetch stage
    top_fetch #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH)
    ) u_fetch (
        .clk       (clk),
        .rst       (rst),
        .PCSrcE    (PCSrcE),
        .PCTargetE (PCTargetE),
        .StallF    (StallF),
        .StallD    (StallD),
        .FlushD    (FlushD),
        
        //branch prediction
        .is_branch_E(BranchE),
        .PC_E(PCE),
        .branch_taken_E(branch_taken_E),
        .branch_resolved_E(branch_resolved_E),
        .predict_taken_F(predict_taken_F),
        .predict_taken_D(predict_taken_D),

        .InstrD    (InstrD),
        .PCD       (PCD),
        .PCPlus4D  (PCPlus4D)
    );


    // Decode stage
    top_decode #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH)
    ) u_decode (
        .clk        (clk),
        .FlushE     (FlushE),
        .StallD     (StallD),
        .StallE     (StallE),
        .InstrD     (InstrD),
        .PCD        (PCD),
        .PCPlus4D   (PCPlus4D),
        .predict_taken_D(predict_taken_D),
        .RegWriteW  (RegWriteW_out),
        .RdW        (RdW_out),
        .ResultW    (ResultW),


        .Rs1D       (Rs1D),
        .Rs2D       (Rs2D),
        .RdD        (RdD),
        .ResultSrcD_isLoad(),      // currently unused, can ignore
        .Rs1E       (Rs1E),
        .Rs2E       (Rs2E),
        .RD1E       (RD1E),
        .RD2E       (RD2E),
        .PCE        (PCE),
        .RdE        (RdE),
        .ImmExtE    (ImmExtE),
        .PCPlus4E   (PCPlus4E),
        .RegWriteE  (RegWriteE),
        .ResultSrcE (ResultSrcE),
        .MemWriteE  (MemWriteE),
        .JumpE      (JumpE),
        .BranchE      (BranchE),
        .BranchIsNE_E (BranchIsNE_E),
        .BranchD      (BranchD),
        .JumpD        (JumpD),
        .ALUControlE(ALUControlE),
        .ALUSrcE    (ALUSrcE),
        .ByteEnE    (ByteEnE),
        .predict_taken_E(predict_taken_E),


        .a0         (a0)           // if your decode exposes a0; else comment this
    );




    top_execute #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .WRITE_WIDTH  (5)
    ) u_execute (
        .clk            (clk),
        .rst            (rst),
        .StallM         (StallM),
        .StallD         (StallD),
        .RegWriteE      (RegWriteE),
        .ResultSrcE     (ResultSrcE),
        .MemWriteE      (MemWriteE),
        .JumpE          (JumpE),
        .BranchE        (BranchE),
        .BranchIsNE_E   (BranchIsNE_E),
        .ALUControlE    (ALUControlE),
        .ALUSrcE        (ALUSrcE),
        .ByteEnE        (ByteEnE),
        .RD1E           (RD1E),
        .RD2E           (RD2E),
        .PCE            (PCE),
        .Rs1E           (Rs1E),
        .Rs2E           (Rs2E),
        .RdE            (RdE),
        .ImmExtE        (ImmExtE),
        .PCPlus4E       (PCPlus4E),
        .predict_taken_E(predict_taken_E),


        .ForwardAE      (ForwardAE),
        .ForwardBE      (ForwardBE),
        .ResultW        (ResultW),
        .ALUResultM_E   (ALUResultM_E),


        .Rs1E_hu        (Rs1E_hu),
        .Rs2E_hu        (Rs2E_hu),
        .RdE_hu         (RdE_hu),
        .RegWriteM      (RegWriteM),
        .ResultSrcM     (ResultSrcM),
        .MemWriteM      (MemWriteM),
        .ALUResultM_M   (ALUResultM_M),
        .WriteDataM     (WriteDataM),
        .RdM            (RdM),
        .PCPlus4M       (PCPlus4M),
        .ByteEnM        (ByteEnM),
        .PCTargetE      (PCTargetE),
        .ResultSrcE_isLoad(ResultSrcE_isLoad),
        .PCSrcE         (PCSrcE),
        
        //branch prediction outputs
        .branch_mispredicted_E(branch_mispredicted_E),
        .is_branch_E(is_branch_E),
        .branch_taken_E(branch_taken_E),
        .branch_resolved_E(branch_resolved_E),
        .PC_E_out(PC_E_out)
    );




    top_memory #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .MEMORY_SIZE  (131072),
        .BASE_ADDRESS (32'h00010000),  // Data memory starts at 0x10000
        .WRITE_WIDTH  (5)
    ) u_memory (
        .clk         (clk),
        .rst         (rst),
        .StallM      (StallM),
        .ALUResultM_M(ALUResultM_M),
        .WriteDataM  (WriteDataM),
        .RdM         (RdM),
        .PCPlus4M    (PCPlus4M),
        .RegWriteM   (RegWriteM),
        .ResultSrcM  (ResultSrcM),
        .MemWriteM   (MemWriteM),
        .ByteEnM     (ByteEnM),


        .ALUResultM_E(ALUResultM_E),
        .ALUResultW  (ALUResultW),
        .ReadDataW   (ReadDataW),
        .RdW         (RdW),
        .PCPlus4W    (PCPlus4W),
        .RegWriteW   (RegWriteW),
        .ResultSrcW  (ResultSrcW),
        .RdM_hu      (RdM_hu),
        .RegWriteM_hu(RegWriteM_hu),

        .MemReadyM   (MemReadyM),
        .CacheHitM   (CacheHitM)
    );




    top_writeback #(
        .DATA_WIDTH (DATA_WIDTH),
        .REG_ADDR_W(5)
    ) u_writeback (
        .RegWriteW   (RegWriteW),
        .ResultSrcW  (ResultSrcW),
        .ALUResultW  (ALUResultW),
        .ReadDataW   (ReadDataW),
        .PCPlus4W    (PCPlus4W),
        .RdW         (RdW),

        .RegWrite_out(RegWriteW_out),
        .Rd_out      (RdW_out),
        .ResultW     (ResultW)
    );




    hazard #(
        .DATA_WIDTH   (DATA_WIDTH),
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .WRITE_WIDTH  (5)
    ) u_hazard (
        .clk               (clk),
        .rst               (rst),
        .Rs1E              (Rs1E_hu),
        .Rs2E              (Rs2E_hu),
        .RdM               (RdM_hu),
        .RdW               (RdW_out),
        .RegWriteM         (RegWriteM_hu),
        .RegWriteW         (RegWriteW_out),
        .MemWriteM         (MemWriteM),
        .ResultSrcM        (ResultSrcM),
        .Rs1D              (Rs1D),
        .Rs2D              (Rs2D),
        .RdE               (RdE_hu),
        .PCSrcE            (PCSrcE),
        .JumpE             (JumpE),
        .JumpD             (JumpD),
        .ResultSrcE_isLoad (ResultSrcE_isLoad),
        .BranchD           (BranchD),
        .branch_mispredicted_E(branch_mispredicted_E),

        .MemEnableM        (MemEnableM),
        .MemReadyM         (MemReadyM),


        .ForwardAE         (ForwardAE),
        .ForwardBE         (ForwardBE),
        .StallF            (StallF),
        .StallD            (StallD),
        .StallE            (StallE),
        .StallM            (StallM),
        .FlushE            (FlushE),
        .FlushD            (FlushD)
    );


endmodule