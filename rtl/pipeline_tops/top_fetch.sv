module top_fetch #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  rst,
    input  logic [ADDR_WIDTH-1:0] PCF,
    output logic [DATA_WIDTH-1:0] InstrF
);

    // Instruction memory instance
    instr_mem instr_mem_inst (
        .Addr(PCF),
        .Data(InstrF)
    );

endmodule

/*

module top_fetch #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,
    input logic PCSrcE,
    input logic [DATA_WIDTH - 1:0] PCTargetE,
    input logic StallF,
    input logic StallD,
    input logic FlushD,

    output logic InstrD,
    output logic PCD,
    output logic PCPlus4D
);

    logic [DATA_WIDTH - 1:0] PCF;

    pc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .en(StallF),
        .PCsrc(PCSrcE),
        .PCBranch(PCTargetE),
        .PCPlus4(PCPlus4F),
        .PC(PCF)
    );

    instr_mem (
        .A(PCF),
        .RD(InstrF)
    );

    F_D #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) F_D_inst (
        .clk(clk),
        .clr(FlushD),
        .en(StallD),
        .InstrF(InstrF),
        .PCF(PCF),
        .PCPlus4F(PCPlus4F),
        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D)
    );

endmodule

*/