module alu_top #(
    parameter ADDRESS_WIDTH = 5,
    parameter DATA_WIDTH = 32,
    parameter CONTROL_WIDTH = 3
)(
    //recall rs1, rs2 are the adresses of registers, with value 
    //ALUop1, ALUop2
    input logic clk,
    input logic RegWrite,
    input logic ALUsrc,
    input logic [ADDRESS_WIDTH-1:0] rs1,
    input logic [ADDRESS_WIDTH-1:0] rs2,
    input logic [ADDRESS_WIDTH-1:0] rd,
    input logic [DATA_WIDTH-1:0] ImmOp,
    input logic [DATA_WIDTH-1:0] PC_plus_4,
    input logic [CONTROL_WIDTH-1:0] ALUctrl,
    input logic MemWrite,
    input logic [2:0] MemOp,
    input logic [1:0] ResultSrc,

    output logic [DATA_WIDTH-1:0] ALUout,

    //for testing ---
    output logic [DATA_WIDTH-1:0] a0,
    output logic [DATA_WIDTH-1:0] a1,
    output logic [DATA_WIDTH-1:0] t1,

    output logic EQ
);

    logic [DATA_WIDTH-1:0] ALUop1;
    logic [DATA_WIDTH-1:0] regOp2;
    logic [DATA_WIDTH-1:0] ALUop2;
    logic [DATA_WIDTH-1:0] ReadData;
    logic [DATA_WIDTH-1:0] Result;

    //REGISTER FILE ---
    reg_file #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) reg_file_inst (
        .clk(clk),
        .WE3(RegWrite),
        .AD1(rs1),
        .AD2(rs2),
        .AD3(rd),
        .WD3(Result),
        .RD1(ALUop1),
        .RD2(regOp2),
        .a0(a0),
        .a1(a1),
        .t1(t1) //A1, A2 unconnected
    );

    alusrc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alusrc_inst (
        .regOp2(regOp2),
        .ImmOp(ImmOp),
        .ALUsrc(ALUsrc),
        .ALUop2(ALUop2)
    );

    alu #(
        .DATA_WIDTH(DATA_WIDTH),
        .CONTROL_WIDTH(CONTROL_WIDTH)
    ) alu_inst (
        .ALUop1(ALUop1),
        .ALUop2(ALUop2),
        .ALUctrl(ALUctrl),
        .ALUout(ALUout),
        .EQ(EQ)
    );

    data_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDRESS_WIDTH(32),
        .MEMORY_SIZE(1024),
        .BASE_ADDRESS(32'h0001_FFFF)
    ) data_mem_inst (
        .clk(clk),
        .WE(MemWrite),
        .ALUResult(ALUout),
        .MemOp(MemOp),
        .WD(regOp2),
        .RD(ReadData)
    );

    res_mux #(
        .DATA_WIDTH(DATA_WIDTH)
    ) res_mux_inst (
        .RD(ReadData),
        .ALUResult(ALUout),
        .PC_plus_4(PC_plus_4),
        .ResultSrc(ResultSrc),
        .Result(Result)
    );

endmodule
