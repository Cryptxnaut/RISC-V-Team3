module top_memory #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter MEMORY_SIZE = 131072,  //128KB for large datasets like gaussian.mem
    parameter BASE_ADDRESS = 32'h0000_0000,
    parameter WRITE_WIDTH = 5
) (
    input logic clk,
    input logic rst,
    input logic [ADDRESS_WIDTH-1:0] ALUResultM_M,
    input logic [DATA_WIDTH-1:0] WriteDataM,
    input logic [4:0] RdM,
    input logic [DATA_WIDTH-1:0] PCPlus4M,

    input logic RegWriteM,
    input logic [1:0] ResultSrcM,
    input logic MemWriteM,
    input logic [2:0] funct3M,

    output logic [ADDRESS_WIDTH-1:0] ALUResultM_E,
    output logic [DATA_WIDTH-1:0] ALUResultW,  //changed bit length
    output logic [DATA_WIDTH-1:0] ReadDataW,
    output logic [4:0] RdW,
    output logic [DATA_WIDTH-1:0] PCPlus4W,

    output logic RegWriteW,
    output logic [1:0] ResultSrcW,
    output logic [4:0] RdM_hu,
    output logic RegWriteM_hu  //fixed name
);

    logic [DATA_WIDTH-1:0] ReadDataM;
    assign ALUResultM_E = ALUResultM_M;

    assign RdM_hu = RdM;  //missing RdM_hu logic
    assign RegWriteM_hu = RegWriteM;

    data_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .MEMORY_SIZE(MEMORY_SIZE),
        .BASE_ADDRESS(BASE_ADDRESS)
    ) data_mem_inst (
        .clk(clk),
        .MemWriteM(MemWriteM),
        .funct3M(funct3M),
        .ALUResultM(ALUResultM_M),
        .WriteDataM(WriteDataM),
        .ReadDataM(ReadDataM)
    );

    M_W #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .WRITE_WIDTH(WRITE_WIDTH)
    ) M_W_inst (
        .clk(clk),
        .rst(rst),
        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .ALUResultM(ALUResultM_M),
        .ReadDataM(ReadDataM),
        .RdM(RdM),
        .PCPlus4M(PCPlus4M),
        .RegWriteW(RegWriteW),
        .ResultSrcW(ResultSrcW),
        .ALUResultW(ALUResultW),
        .ReadDataW(ReadDataW),
        .RdW(RdW),
        .PCPlus4W(PCPlus4W)
    );

endmodule
