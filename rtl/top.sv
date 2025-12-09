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
    input  logic trigger, //need for comm with vbuddy.
    output logic [DATA_WIDTH-1:0] a0,

    //outputs below are for testing purposes, to open these buses to verilator
    //note a0= reg10, defined as IO in whole CPU
    output logic [31:0] pc_out,
    output logic [31:0] reg6,
    output logic [31:0] reg11,
    output logic [31:0] PCSrc_testing
);

    //Program Counter and Instruction --- 
    logic [DATA_WIDTH-1:0] PC;
    logic [DATA_WIDTH-1:0] PC_plus_4;
    logic [DATA_WIDTH-1:0] instr;
    logic [DATA_WIDTH-1:0] ImmExt;
    logic [31:0] jalr_target;
    logic [31:0] target;
 
    //Control Unit Outputs ---
    logic RegWrite;
    logic ALUSrc;
    logic [1:0] ImmSrc;
    logic PCSrc;
    logic [CONTROL_WIDTH-1:0] ALUctrl;
    logic [1:0] ResultSrc;
    logic MemWrite;
    logic [2:0] MemOp;
    logic JALR;
    logic PCSrc_reg;
    logic UsePC;
    logic UseZero;


    //Register file signals --- 
    logic [ADDRESS_WIDTH-1:0] rs1;
    logic [ADDRESS_WIDTH-1:0] rs2;
    logic [ADDRESS_WIDTH-1:0] rd;

    //ALU Signals ---
    logic [DATA_WIDTH-1:0] ALUop1_raw; //Base ALUop1. will be changed if LUI or AUIPC
    logic [DATA_WIDTH-1:0] ALUop1;
    logic [DATA_WIDTH-1:0] regOp2;
    logic [DATA_WIDTH-1:0] ALUop2;
    logic [DATA_WIDTH-1:0] ALUOut;
    logic [DATA_WIDTH-1:0] ALUResult;
    logic EQ;

    //Data memory signals ---
    logic [DATA_WIDTH-1:0] WD;
    logic [DATA_WIDTH-1:0] RD;

    //Result MUX Signal ---
    logic [DATA_WIDTH-1:0] Result; //final result to register file

    //instruction decoding ---
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];

    //TESTING PURPOSES ONLY ---
    assign pc_out = PC;
    assign PCSrc_testing = PCSrc;
        // assign reg6 = rf_inst.regFile[6]; 
        // assign reg11 = rf_inst.regFile[11];

    
    //assign reg6 = rf_inst.t1;
    //assign reg11 = rf_inst.a1;

    //PCIncrementation and Assigns for JALR/RET ---
    assign PC_plus_4 = PC +4;
    assign jalr_target = ((ALUop1+ImmExt)&~1);
    assign target = JALR ? jalr_target: (PC+ImmExt);

    //ALUOp1 determination for AUIPC + LUI ---
    assign ALUop1 = UsePC ? PC:
                    UseZero ? 32'b0:
                            ALUop1_raw;

    //RESULT MUX: ALU result, memory data, or PC+4 ---

    res_mux #(
        .DATA_WIDTH(DATA_WIDTH)
    ) res_mux_inst (
        .RD(RD),
        .ALUResult(ALUOut),
        .PC_plus_4(PC_plus_4),
        .ResultSrc(ResultSrc),
        .Result(Result)
    );


    // DEBUGGING
    /*
    initial begin
        $display("=== CPU STARTING ===");
    end

    always @(posedge clk) begin
        if (!rst & PC<30) begin
            $display("Cycle: PC=%h, instr=%h, a0=%h", PC, instr, a0);
            $display("I-type imm = %h for instruction %h", ALUop1, instr);
        end
    end
    */







    
    assign ALUResult = ALUOut; //connects ALUout to ALUresult for data mem adr
    assign WD = regOp2; //connect regOp2 to WD for store ins



    //PROGRAM COUNTER ---
    pc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .PCsrc(PCSrc),
        .target(target),
        .PC(PC)
    );

    //INSTRUCTION MEMORY ---
    instr_mem #(
        .INIT_FILE("program.hex")
    ) instr_mem_inst (
        .A(PC),
        .RD(instr)
    );

    //CONTROL UNIT ---
    control_unit CU (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        .EQ(EQ),

        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .ImmSrc(ImmSrc),
        .PCSrc(PCSrc),
        .ALUctrl(ALUctrl),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .MemOp(MemOp),
        .JALR(JALR),
        .UsePC(UsePC),
        .UseZero(UseZero)
    );

    //SIGN EXTEND --- 
    sign_extend SE (
        .instr(instr),
        .ImmSrc(ImmSrc),
        .ImmOp(ImmExt)
    );

    //DATA MEMORY --- 
    data_mem #(
        .INIT_FILE("data.hex")
    ) data_mem_inst (
        .clk(clk),
        .WE(MemWrite),
        .ALUResult(ALUResult),
        .MemOp(MemOp),
        .WD(WD),
        .RD(RD)
    );

    //REGISTER FILE --- 
    reg_file #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) rf_inst (
        .clk(clk),
        .WE3(RegWrite),
        .AD1(rs1),
        .AD2(rs2),
        .AD3(rd),
        .WD3(Result),
        .RD1(ALUop1_raw),
        .RD2(regOp2),
        .a0(a0)
        //.a1(regFile[11]),
        //.a2(regFile[6])
    );

    //ALU SOURCE
    alusrc alusrc_inst (
        .regOp2(regOp2),
        .ImmOp(ImmExt),
        .ALUsrc(ALUSrc),
        .ALUop2(ALUop2)
    );

    //ALU
    alu #(
        .DATA_WIDTH(DATA_WIDTH),
        .CONTROL_WIDTH(CONTROL_WIDTH)
    ) alu_inst (
        .ALUop1(ALUop1),
        .ALUop2(ALUop2),
        .ALUctrl(ALUctrl),
        .ALUout(ALUOut),
        .EQ(EQ)
    );

    // AFTER your other signals, ADD THIS ALWAYS BLOCK:
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            PCSrc_reg <= 1'b0;
        end else begin
            PCSrc_reg <= PCSrc;
        end
    end




endmodule


