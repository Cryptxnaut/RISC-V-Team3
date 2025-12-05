/*
Top module has:

Program Counter (PC) – points to the current instruction.

Instruction memory (instr_mem) – stores instructions.

Control unit (CU) – decodes instructions.

Sign extend (SE) – generates immediate values.

Register file (reg_file) – stores the CPU registers.

ALU – performs arithmetic/logical operations.

ALUsrc – chooses ALU second operand (register or immediate).

So can execute instructions that only read/write registers or use immediate values.
But cannot load from or store to memory, because there’s no data memory.
*/

module top #(
    parameter ADDRESS_WIDTH = 5,
    parameter DATA_WIDTH    = 32,
    parameter CONTROL_WIDTH = 3
)(
    input  logic clk,
    input  logic rst,
    output logic [DATA_WIDTH-1:0] a0,

    //outputs below are for testing purposes, to open these buses to verilator
    //note a0= reg10, defined as IO in whole CPU
    output logic [31:0] pc_out,
    output logic [31:0] reg6,
    output logic [31:0] reg11,
    output logic [31:0] PCSrc_testing
);

    logic [DATA_WIDTH-1:0] PC;
    logic [DATA_WIDTH-1:0] instr;
    logic [DATA_WIDTH-1:0] ImmExt;
 
    logic RegWrite;
    logic ALUSrc;
    logic [1:0] ImmSrc;
    logic PCSrc;
    logic [CONTROL_WIDTH-1:0] ALUctrl;

    logic [ADDRESS_WIDTH-1:0] rs1;
    logic [ADDRESS_WIDTH-1:0] rs2;
    logic [ADDRESS_WIDTH-1:0] rd;

    logic [DATA_WIDTH-1:0] ALUop1;
    logic [DATA_WIDTH-1:0] regOp2;
    logic [DATA_WIDTH-1:0] ALUop2;
    logic [DATA_WIDTH-1:0] ALUout;
    logic EQ;

    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];

    assign pc_out = PC;
    assign PCSrc_testing = PCSrc;
        // assign reg6 = rf_inst.regFile[6]; 
        // assign reg11 = rf_inst.regFile[11];
    assign reg6 = rf_inst.t1;
    assign reg11 = rf_inst.a1;

    pc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .PCsrc(PCSrc),
        .ImmExt(ImmExt),
        .PC(PC)
    );


    instr_mem #(
        .INIT_FILE("../rtl/IntegrationProgram.mem")
    ) instr_mem_inst (
        .A(PC),
        .RD(instr)
    );
    control_unit CU (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        .EQ(EQ),

        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .ImmSrc(ImmSrc),
        .PCSrc(PCSrc),
        .ALUctrl(ALUctrl)
    );


    sign_extend SE (
        .instr(instr),
        .ImmSrc(ImmSrc),
        .ImmOp(ImmExt)
    );


    reg_file #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) rf_inst (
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

    alusrc alusrc_inst (
        .regOp2(regOp2),
        .ImmOp(ImmExt),
        .ALUsrc(ALUSrc),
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
