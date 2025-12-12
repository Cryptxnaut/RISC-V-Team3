module top_top #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH    = 32
) (
    input  logic                  clk,
    input  logic                  rst,
    input  logic                  trigger,    //For testbench compatibility (unused)
    output logic [DATA_WIDTH-1:0] a0
);

    // Fetch / Decode side
    logic [DATA_WIDTH-1:0]  PCTargetE;
    logic                   StallF, StallD;
    logic                   FlushD;
    logic [ADDRESS_WIDTH-1:0] InstrD;
    logic [DATA_WIDTH-1:0]    PCD;
    logic [DATA_WIDTH-1:0]    PCPlus4D;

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
    logic                   JalrE;
    logic                   BranchIsNE_E;
    logic [2:0]             ALUControlE;
    logic                   ALUSrcE;
    logic [1:0]             ALUOp1SrcE;
    logic [2:0]             funct3E;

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
    logic [2:0]             funct3M;
    logic                   ResultSrcE_isLoad;
    logic                   PCSrcE;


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
        .rst        (rst),
        .FlushE     (FlushE),
        .InstrD     (InstrD),
        .PCD        (PCD),
        .PCPlus4D   (PCPlus4D),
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
        .JalrE      (JalrE),
        .BranchE    (BranchE),
        .BranchIsNE_E(BranchIsNE_E),
        .ALUControlE(ALUControlE),
        .ALUSrcE    (ALUSrcE),
        .ALUOp1SrcE (ALUOp1SrcE),
        .funct3E    (funct3E),


        .a0         (a0)           // if your decode exposes a0; else comment this
    );




    top_execute #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .WRITE_WIDTH  (5)
    ) u_execute (
        .clk            (clk),
        .rst            (rst),
        .RegWriteE      (RegWriteE),
        .ResultSrcE     (ResultSrcE),
        .MemWriteE      (MemWriteE),
        .JumpE          (JumpE),
        .JalrE          (JalrE),
        .BranchE        (BranchE),
        .BranchIsNE_E   (BranchIsNE_E),
        .ALUControlE    (ALUControlE),
        .ALUSrcE        (ALUSrcE),
        .ALUOp1SrcE     (ALUOp1SrcE),
        .funct3E        (funct3E),
        .RD1E           (RD1E),
        .RD2E           (RD2E),
        .PCE            (PCE),
        .Rs1E           (Rs1E),
        .Rs2E           (Rs2E),
        .RdE            (RdE),
        .ImmExtE        (ImmExtE),
        .PCPlus4E       (PCPlus4E),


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
        .funct3M        (funct3M),
        .PCTargetE      (PCTargetE),
        .ResultSrcE_isLoad(ResultSrcE_isLoad),
        .PCSrcE         (PCSrcE)
    );




    top_memory #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .MEMORY_SIZE  (131072),  //128KB for large datasets
        .BASE_ADDRESS (32'h0001_0000),  //Match test expectations
        .WRITE_WIDTH  (5)
    ) u_memory (
        .clk         (clk),
        .rst         (rst),
        .ALUResultM_M(ALUResultM_M),
        .WriteDataM  (WriteDataM),
        .RdM         (RdM),
        .PCPlus4M    (PCPlus4M),
        .RegWriteM   (RegWriteM),
        .ResultSrcM  (ResultSrcM),
        .MemWriteM   (MemWriteM),
        .funct3M     (funct3M),


        .ALUResultM_E(ALUResultM_E),
        .ALUResultW  (ALUResultW),
        .ReadDataW   (ReadDataW),
        .RdW         (RdW),
        .PCPlus4W    (PCPlus4W),
        .RegWriteW   (RegWriteW),
        .ResultSrcW  (ResultSrcW),
        .RdM_hu      (RdM_hu),
        .RegWriteM_hu(RegWriteM_hu)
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
        .Rs1E              (Rs1E_hu),
        .Rs2E              (Rs2E_hu),
        .RdM               (RdM_hu),
        .RdW               (RdW_out),
        .RegWriteM         (RegWriteM_hu),
        .RegWriteW         (RegWriteW_out),
        .Rs1D              (Rs1D),
        .Rs2D              (Rs2D),
        .RdE               (RdE_hu),
        .PCSrcE            (PCSrcE),
        .ResultSrcE_isLoad (ResultSrcE_isLoad),


        .ForwardAE         (ForwardAE),
        .ForwardBE         (ForwardBE),
        .StallF            (StallF),
        .StallD            (StallD),
        .FlushE            (FlushE),
        .FlushD            (FlushD)
    );


endmodule
