module top_writeback #(
    parameter DATA_WIDTH = 32,
    parameter REG_ADDR_W = 5
)(
    // Inputs from M_W register
    input  logic                 RegWriteW,
    input  logic [1:0]           ResultSrcW,
    input  logic [DATA_WIDTH-1:0] ALUResultW,
    input  logic [DATA_WIDTH-1:0] ReadDataW,
    input  logic [DATA_WIDTH-1:0] PCPlus4W,
    input  logic [REG_ADDR_W-1:0] RdW,

    // Output to register file in decode stage
    output logic                 RegWrite_out,
    output logic [REG_ADDR_W-1:0] Rd_out,
    output logic [DATA_WIDTH-1:0] ResultW
);

    assign RegWrite_out = RegWriteW;
    assign Rd_out       = RdW;

    res_mux #(.DATA_WIDTH(DATA_WIDTH)) resmux_inst (
        .ReadDataW(ReadDataW),
        .ALUResultW(ALUResultW),
        .PCPlus4W(PCPlus4W),
        .ResultSrcW(ResultSrcW),
        .ResultW(ResultW)
    );


endmodule
