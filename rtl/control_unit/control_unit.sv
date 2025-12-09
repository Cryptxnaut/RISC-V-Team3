//AUIPC and lui wonky
module control_unit (
    input  logic [6:0] opcode,   // instr[6:0]
    input  logic [2:0] funct3,   // instr[14:12]
    input  logic [6:0] funct7,   // instr[31:25]
    input  logic       EQ,       // equality flag from ALU

    output logic       RegWrite,
    output logic       ALUSrc,
    output logic [1:0] ImmSrc,    // 00=I, 01=S, 10=B, 11=J
    output logic       PCSrc,
    output logic [2:0] ALUctrl,
    output logic [1:0] ResultSrc, // 00=ALU, 01=LoadData, 10=PC+4
    output logic       MemWrite,
    output logic [2:0] MemOp,
    output logic UsePC, //for AUIPC instruction
    output logic UseZero, //for LUI instruction
    output logic JALR
);

    localparam OP_LUI      = 7'b0110111;
    localparam OP_AUIPC    = 7'b0010111;
    localparam OP_JAL      = 7'b1101111;
    localparam OP_JALR     = 7'b1100111;
    localparam OP_BRANCH   = 7'b1100011; //done
    localparam OP_LOAD     = 7'b0000011;
    localparam OP_STORE    = 7'b0100011; //done
    localparam OP_OPIMM    = 7'b0010011; //done
    localparam OP_OP       = 7'b0110011; 

    always_comb begin
        //Defaults
        RegWrite   = 1'b0;
        ALUSrc     = 1'b0;
        ImmSrc     = 2'b00;
        PCSrc      = 1'b0;
        ALUctrl    = 3'b000;
        ResultSrc  = 2'b00;
        MemWrite   = 1'b0;
        MemOp      = 3'b000;
        UsePC = 1'b0;
        UseZero = 1'b0;
        JALR = 1'b0;

        unique case (opcode)

            // Loads
            OP_LOAD: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1;     // base + imm
                ImmSrc    = 2'b00;    // I-type imm
                ALUctrl   = 3'b000;   // ADD for address
                ResultSrc = 2'b01;    // from memory
                MemWrite  = 1'b0;
                PCSrc     = 1'b0;
                MemOp = funct3;       //LB/LH/LBU/LHU/LW
            end

            // Stores
            OP_STORE: begin
                RegWrite  = 1'b0;
                ALUSrc    = 1'b1;     // base + imm
                ImmSrc    = 2'b01;    // S-type imm
                ALUctrl   = 3'b000;   // ADD for address
                MemWrite  = 1'b1;     // write memory
                ResultSrc = 2'b00;
                PCSrc     = 1'b0;
                MemOp = funct3;       //SB/SH/SW...
            end

            // Branches
            OP_BRANCH: begin
                RegWrite  = 1'b0;
                ALUSrc    = 1'b0;
                ImmSrc    = 2'b10;
                ALUctrl   = 3'b001;   // SUB
                MemWrite  = 1'b0;
                ResultSrc = 2'b00;
                unique case (funct3)
                    3'b000: PCSrc = EQ;    // beq
                    3'b001: PCSrc = ~EQ;   // bne
                    default: PCSrc = 1'b0;
                endcase
            end

            // I-Type ALU
            OP_OPIMM: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1;     // rs1 + imm
                ImmSrc    = 2'b00;    // I-type imm
                MemWrite  = 1'b0;
                ResultSrc = 2'b00;
                PCSrc     = 1'b0;

                unique case (funct3)
                    3'b000: ALUctrl = 3'b000; // ADDI
                    3'b111: ALUctrl = 3'b010; // ANDI
                    3'b110: ALUctrl = 3'b011; // ORI
                    3'b010: ALUctrl = 3'b100; // SLTI
                    default: ALUctrl = 3'b000; // default to ADD
                endcase
            end

            // R-TYPE ALU
            OP_OP: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b0;
                ImmSrc    = 2'b00;
                MemWrite  = 1'b0;
                ResultSrc = 2'b00;
                PCSrc     = 1'b0;

                unique case ({funct7[5], funct3})  // only bit 5 of funct7 matters
                    4'b0_000: ALUctrl = 3'b000; // ADD
                    4'b1_000: ALUctrl = 3'b001; // SUB
                    4'b0_111: ALUctrl = 3'b010; // AND
                    4'b0_110: ALUctrl = 3'b011; // OR
                    4'b0_010: ALUctrl = 3'b100; // SLT
                    default:  ALUctrl = 3'b000;
                endcase
            end

            // J type instructions
            OP_JAL: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b0;
                ImmSrc    = 2'b11;
                MemWrite  = 1'b0;
                ResultSrc = 2'b10;    // rd = PC+4
                PCSrc     = 1'b1;     // always jump
                ALUctrl   = 3'b000;
            end

            OP_JALR: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1;
                ImmSrc    = 2'b00;   // I-type
                ResultSrc = 2'b10;   // PC+4
                ALUctrl   = 3'b000;  // rs1 + imm
                PCSrc     = 1'b1;    // always jump
                JALR = 1'b1;
            end

            OP_LUI: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1; // must add the immediate
                ImmSrc    = 2'b11;   // U-type
                ALUctrl   = 3'b000;  // pass imm via ADD
                ResultSrc = 2'b00;
                UseZero = 1'b1;
            end

            //corrected
            OP_AUIPC: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1;
                ImmSrc    = 2'b11;   // U-type
                ALUctrl   = 3'b000;  // PC + imm
                UsePC = 1'b1;
            end

            default: begin
                // NOP / illegal instruction → keep defaults
            end
        endcase
    end


endmodule



