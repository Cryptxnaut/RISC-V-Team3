module control_unit (
    input  logic [6:0] opcode,   // instr[6:0]
    input  logic [2:0] funct3,   // instr[14:12]
    input  logic [6:0] funct7,   // instr[31:25]
    input  logic       EQ,       // equality flag from ALU

    output logic       RegWrite,
    output logic       ALUSrc,
    output logic [1:0] ImmSrc,
    output logic       PCSrc,
    output logic [2:0] ALUctrl,
    output logic       ResultSrc,
    output logic       MemWrite
);

    localparam OPCODE_OPIMM  = 7'b0010011;  // addi
    localparam OPCODE_STORE  = 7'b0100011;  // sw
    localparam OPCODE_BRANCH = 7'b1100011;  // beq / bne

    always_comb begin
        // Defaults
        RegWrite = 1'b0;
        ALUSrc   = 1'b0;
        ImmSrc   = 2'b00;
        PCSrc    = 1'b0;
        ALUctrl  = 3'b000;
        ResultSrc = 1'b0;
        MemWrite = 1'b0;

        unique case (opcode)

            // I-type
            OPCODE_OPIMM: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                ImmSrc   = 2'b00;
                PCSrc    = 1'b0;
                ResultSrc = 1'b0;
                MemWrite = 1'b0;

                // addi
                unique case (funct3)
                    3'b000: ALUctrl = 3'b000;   // ADD
                    default: ALUctrl = 3'b000;
                endcase
            end

            // S-type: sw
            OPCODE_STORE: begin
                RegWrite = 1'b0;
                ALUSrc   = 1'b1;
                ImmSrc   = 2'b01;
                PCSrc    = 1'b0;
                ALUctrl  = 3'b000;    // ADD for address calculation
                ResultSrc = 1'b0;
                MemWrite = 1'b1;
            end

            // B-type: beq, bne
            OPCODE_BRANCH: begin
                RegWrite = 1'b0;
                ALUSrc   = 1'b0;
                ImmSrc   = 2'b10;
                ALUctrl  = 3'b001;   // SUB for comparison
                ResultSrc = 1'b0;
                MemWrite = 1'b0;

                // Branch  depends on beq vs bne and EQ flag
                unique case (funct3)
                    3'b000: PCSrc = EQ;    // beq
                    3'b001: PCSrc = ~EQ;   // bne
                    default: PCSrc = 1'b0;
                endcase
            end

            default: begin
            end
        endcase
    end

endmodule

