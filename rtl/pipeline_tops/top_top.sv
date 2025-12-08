module top_top #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,
    output logic [DATA_WIDTH-1:0] a0
);

    logic PCSrc;
    logic [DATA_WIDTH-1:0] PCTargetE;
    logic StallF;
    logic StallD;
    logic FlushD;
    logic [ADDRESS_WIDTH-1:0] InstrD;
    logic [DATA_WIDTH-1:0] PCD;
    logic [DATA_WIDTH-1:0] PCPlus4D;

    logic FlushE;
    logic RegWriteW_out;
    logic [4:0] RdW_out;
    logic [DATA_WIDTH-1:0] ResultW;
    logic [4:0] Rs1D;
    logic [4:0] Rs2D;
    logic [4:0] RdD;
    logic ResultSrcD_isLoad;
    logic [4:0] Rs1E;
    logic [4:0] Rs2E;
    logic [DATA_WIDTH-1:0] RD1E;
    logic [DATA_WIDTH-1:0] RD2E;
    logic [DATA_WIDTH-1:0] PCE;
    logic [4:0] RdE;
    logic [DATA_WIDTH-1:0] ImmExtE;
    logic [DATA_WIDTH-1:0] PCPlus4E;
    logic RegWriteE;
    logic [1:0] ResultSrcE;
    logic MemWriteE;
    logic JumpE;
    logic BranchE;
    logic [2:0] ALUControlE;
    logic ALUSrcE;

    logic [1:0] ForwardAE;
    logic [1:0] ForwardBE;
    //logic [DATA_WIDTH-1:0] ResultW;  //overlapping
    logic [ADDRESS_WIDTH-1:0] ALUResultM_E;
    logic [4:0] Rs1E_hu;
    logic [4:0] Rs2E_hu;
    logic [4:0] RdE_hu;  //added missing output
    logic RegWriteM;
    logic [1:0] ResultSrcM;
    logic MemWriteM;
    logic [ADDRESS_WIDTH-1:0] ALUResultM_M;
    logic [DATA_WIDTH-1:0] WriteDataM;
    logic [4:0] RdM;
    logic [DATA_WIDTH-1:0] PCPlus4M;
    logic ResultSrcE_isLoad;  //added this output into hazard unit
    logic PCSrcE;

    logic [DATA_WIDTH-1:0] ALUResultW;
    logic [DATA_WIDTH-1:0] ReadDataW;
    logic [4:0] RdW;
    logic [DATA_WIDTH-1:0] PCPlus4W;
    logic RegWriteW;
    logic [1:0] ResultSrcW;
    logic [4:0] RdM_hu;
    logic RegWriteM_hu;


    top_fetch (
        .clk(clk),
        .rst(rst),
        .PCSrcE(PCSrcE),
        .PCTargetE(PCTargetE),
        .StallF(StallF),
        .StallD(StallD),
        .FlushD(FlushD),

        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D)
    );

    top_decode (
        .clk(clk),
        .FlushE(FlushE),
        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D),
        .RegWriteW(RegWriteW_out),
        .RdW(RdW_out),
        .ResultW(ResultW),

        .Rs1D(Rs1D),
        .Rs2D(Rs2D),
        .RdD(RdD),
        .ResultSrcD_isLoad(ResultSrcD_isLoad),  //don't think this is needed?
        .Rs1E(Rs1E),
        .Rs2E(Rs2E),
        .RD1E(RD1E),
        .RD2E(RD2E),
        .PCE(PCE),
        .RdE(RdE),
        .ImmExtE(ImmExtE),
        .PCPlus4E(PCPlus4E),
        .RegWriteE(RegWriteE),
        .ResultSrcE(ResultSrcE),
        .MemWriteE(MemWriteE),
        .JumpE(JumpE),
        .BranchE(BranchE),
        .ALUControlE(ALUControlE),
        .ALUSrcE(ALUSrcE)
    );

    top_execute (
        .clk(clk),
        .RegWriteE(RegWriteE),
        .ResultSrcE(ResultSrcE),
        .MemWriteE(MemWriteE),
        .JumpE(JumpE),
        .BranchE(BranchE),
        .ALUControlE(ALUControlE),
        .ALUSrcE(ALUSrcE),
        .RD1E(RD1E),
        .RD2E(RD2E),
        .PCE(PCE),
        .Rs1E(Rs1E),
        .Rs2E(Rs2E),
        .RdE(RdE),
        .ImmExtE(ImmExtE),
        .PCPlus4E(PCPlus4E),
        .ForwardAE(ForwardAE),
        .ForwardBE(ForwardBE),
        .ResultW(ResultW),
        .ALUResultM_E(ALUResultM_E),

        .Rs1E_hu(Rs1E_hu),
        .Rs2E_hu(Rs2E_hu),
        .RdE_hu(RdE_hu),  //added missing output
        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .MemWriteM(MemWriteM),
        .ALUResultM_M(ALUResultM_M),
        .WriteDataM(WriteDataM),
        .RdM(RdM),
        .PCPlus4M(PCPlus4M),
        .PCTargetE(PCTargetE),
        .ResultSrcE_isLoad(ResultSrcE_isLoad),
        .PCSrcE(PCSrcE)
    );

    top_memory (
        .clk(clk),
        .rst(rst),
        .ALUResultM_M(ALUResultM_M),
        .WriteDataM(WriteDataM),
        .RdM(RdM),
        .PCPlus4M(PCPlus4M),
        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .MemWriteM(MemWriteM),

        .ALUResultM_E(ALUResultM_E),
        .ALUResultW(ALUResultW),
        .ReadDataW(ReadDataW),
        .RdW(RdW),
        .PCPlus4W(PCPlus4W),
        .RegWriteW(RegWriteW),
        .ResultSrcW(ResultSrcW),
        .RdM_hu(RdM_hu),
        .RegWriteM_hu(RegWriteM_hu)
    );

    top_writeback (
        .RegWriteW(RegWriteW),
        .ResultSrcW(ResultSrcW),
        .ALUResultW(ALUResultW),
        .ReadDataW(ReadDataW),
        .PCPlus4W(PCPlus4W),
        .RdW(RdW),

        .RegWrite_out(RegWriteW_out),
        .Rd_out(RdW_out),
        .ResultW(ResultW)
    );

    top_hazard (
        .Rs1E(Rs1E_hu),
        .Rs2E(Rs2E_hu),
        .RdM(RdM_hu),
        .RdW(RdW_out),
        .RegWriteM(RegWriteM_hu),
        .RegWriteW(RegWriteW_out),
        .Rs1D(Rs1D),
        .Rs2D(Rs2D),
        .RdE(RdE_hu),
        .PCSrcE(PCSrcE),
        .ResultSrcE_isLoad(ResultSrcE_isLoad),

        .ForwardAE(ForwardAE),
        .ForwardBE(ForwardBE),
        .StallF(StallF),
        .StallD(StallD),
        .FlushD(FlushD),
        .FlushE(FlushE)
    );

endmodule
