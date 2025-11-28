module top #(
    parameter ADDRESS_WIDTH = 5,
    parameter DATA_WIDTH = 32,
    parameter CONTROL_WIDTH = 3,
)(
    input logic clk,
    input logic rst,
    output logic [DATA_WIDTH-1:0] a0,
);

    logic PCsrc,
    logic [DATA_WIDTH-1:0] PC;
    logic [DATA_WIDTH-1:0] ImmOp;
    logic [DATA_WIDTH-1:0] instr;
    logic [1:0] ImmSrc;
    logic EQ;
    logic RegWrite;
    logic ALUsrc;
    logic [CONTROL_WIDTH-1:0] ALUctrl;
    logic [ADDRESS_WIDTH-1:0] rs1;
    logic [ADDRESS_WIDTH-1:0] rs2;
    logic [ADDRESS_WIDTH-1:0] rd;
    logic [DATA_WIDTH-1:0] ALUop1;
    logic [DATA_WIDTH-1:0] regOp2;
    logic [DATA_WIDTH-1:0] ALUop2;
    logic ALUout;

    pc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .PCsrc(PCsrc),
        .ImmOp(ImmOp),
        .PC(PC)
    )

    instr_mem (
        .A(PC),
        .RD(instr)
    )

    sign_extend (
        .instr(instr),
        .ImmSrc(ImmSrc),
        .ImmOp(ImmOp)
    )

    control_unit (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        .EQ(EQ),
        .RegWrite(RegWrite),
        .ALUSrc(ALUsrc),
        .ImmSrc(ImmSrc),
        .PCSrc(PCsrc),
        .ALUctrl(ALUctrl)
    )

    reg_file #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) reg_file_inst (
        .clk(clk),
        .WE3(RegWrite),
        .AD1(rs1),
        .AD2(rs2),
        .AD3(rd),
        .WD3(ALUout),
        .RD1(ALUop1),
        .RD2(regOp2),
        .a0(a0)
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

endmodule

