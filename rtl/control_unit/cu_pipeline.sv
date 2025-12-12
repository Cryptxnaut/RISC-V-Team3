module cu_pipeline (
    input  logic [6:0] opcode,   // instr[6:0]
    input  logic [2:0] funct3,   // instr[14:12]
    input  logic [6:0] funct7,   // instr[31:25]

    output logic       RegWrite,
    output logic       ALUSrc,
    output logic [1:0] ImmSrc,    
    output logic [2:0] ALUctrl,
    output logic [1:0] ResultSrc,
    output logic       MemWrite,
    output logic       Branch,
    output logic       Jump,
    output logic       BranchIsNE, // output added to indicate BNE instruction
    output logic       Jalr,
    output logic [1:0] ALUOp1Src    // 00=RS1, 01=PC, 10=0 (for LUI)
);

    localparam OP_LUI      = 7'b0110111;
    localparam OP_AUIPC    = 7'b0010111;
    localparam OP_JAL      = 7'b1101111;
    localparam OP_JALR     = 7'b1100111;
    localparam OP_BRANCH   = 7'b1100011;
    localparam OP_LOAD     = 7'b0000011;
    localparam OP_STORE    = 7'b0100011;
    localparam OP_OPIMM    = 7'b0010011;
    localparam OP_OP       = 7'b0110011;

    always_comb begin
        
        // Default control values
        RegWrite   = 0;
        ALUSrc     = 0;
        ImmSrc     = 2'b00;
        ALUctrl    = 3'b000;
        ResultSrc  = 2'b00;
        MemWrite   = 0;
        Branch     = 0;
        Jump       = 0;
        BranchIsNE = 0;
        Jalr       = 0;
        ALUOp1Src  = 2'b00;  // default: use RS1

        unique case (opcode)

            // LOAD
            OP_LOAD: begin
                RegWrite  = 1;
                ALUSrc    = 1;
                ImmSrc    = 2'b00;
                ALUctrl   = 3'b000;
                ResultSrc = 2'b01;
            end

            // STORE
            OP_STORE: begin
                ALUSrc    = 1;
                ImmSrc    = 2'b01;
                ALUctrl   = 3'b000;
                MemWrite  = 1;
            end

            // BRANCH
            OP_BRANCH: begin
                ALUSrc    = 0;
                ImmSrc    = 2'b10;       // B-type
                ALUctrl   = 3'b001;      // SUB used for comparison
                Branch    = 1;

                unique case (funct3)
                    3'b000: begin
                        // BEQ
                        BranchIsNE = 0;  // branch if ZeroE == 1
                    end
                    3'b001: begin
                        // BNE
                        BranchIsNE = 1;  // branch if ZeroE == 0
                    end
                    default: begin
                        BranchIsNE = 0;
                    end
                endcase
            end


            // I-TYPE ALU
            OP_OPIMM: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ImmSrc   = 2'b00;

                unique case (funct3)
                    3'b000: ALUctrl = 3'b000; // ADDI
                    3'b111: ALUctrl = 3'b010; // ANDI
                    3'b110: ALUctrl = 3'b011; // ORI
                    3'b010: ALUctrl = 3'b100; // SLTI
                    default: ALUctrl = 3'b000;
                endcase
            end

            // R-TYPE ALU
            OP_OP: begin
                RegWrite = 1;

                unique case ({funct7[5], funct3})
                    4'b0_000: ALUctrl = 3'b000; // ADD
                    4'b1_000: ALUctrl = 3'b001; // SUB
                    4'b0_111: ALUctrl = 3'b010; // AND
                    4'b0_110: ALUctrl = 3'b011; // OR
                    4'b0_010: ALUctrl = 3'b100; // SLT
                    default:  ALUctrl = 3'b000;
                endcase
            end

            // JAL
            OP_JAL: begin
                RegWrite  = 1;
                ImmSrc    = 2'b11;  // J-type
                ResultSrc = 2'b10;  // PC+4
                Jump      = 1;
                Jalr      = 0;
            end

            // JALR
            OP_JALR: begin
                RegWrite  = 1;
                ALUSrc    = 1;
                ImmSrc    = 2'b00;
                ResultSrc = 2'b10; 
                ALUctrl   = 3'b000;
                Jump      = 1;
                Jalr      = 1;
            end

            // LUI
            OP_LUI: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ImmSrc   = 2'b11;
                ALUctrl  = 3'b000;
                ALUOp1Src = 2'b10;  // use 0 for SrcAE
            end

            // AUIPC
            OP_AUIPC: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ImmSrc   = 2'b11;
                ALUctrl  = 3'b000;
                ALUOp1Src = 2'b01;  // use PC for SrcAE
            end

            default: begin
                // safe defaults for illegal/unimplemented instructions
                RegWrite   = 0;
                ALUSrc     = 0;
                ImmSrc     = 2'b00;
                ALUctrl    = 3'b000;
                ResultSrc  = 2'b00;
                MemWrite   = 0;
                Branch     = 0;
                Jump       = 0;
                BranchIsNE = 0;
                Jalr       = 0;
                ALUOp1Src  = 2'b00;
            end

        endcase
    end

endmodule
