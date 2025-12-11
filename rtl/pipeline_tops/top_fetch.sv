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

    output logic [ADDRESS_WIDTH-1:0] InstrD,
    output logic [DATA_WIDTH-1:0] PCD,
    output logic [DATA_WIDTH-1:0] PCPlus4D,  //added in appropriate bit lengths

    output logic [ADDRESS_WIDTH-1:0] PCF,
    output logic [31:0] InstrF
);

    //logic [DATA_WIDTH - 1:0] InstrF;
    //logic [DATA_WIDTH - 1:0] PCF;
    logic [DATA_WIDTH - 1:0] PCPlus4F;


    pc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .en(~StallF),
        .PCsrc(PCSrcE),
        .PCBranch(PCTargetE),
        .PCPlus4(PCPlus4F),
        .PC(PCF)
    );

    instr_mem instr_mem_inst(
        .A(PCF),
        .RD(InstrF)
    );

    F_D #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) F_D_inst (
        .clk(clk),
        .rst(rst),
        .clr(FlushD),
        .en(~StallD),
        .InstrF(InstrF),
        .PCF(PCF),
        .PCPlus4F(PCPlus4F),
        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D)
    );

endmodule

