module cu_pipeline (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic        RegWrite,
    output logic        ALUSrc,
    output logic [1:0]  ImmSrc,
    output logic [2:0]  ALUctrl,
    output logic [1:0]  ResultSrc,
    output logic        MemWrite,
    output logic [2:0]  MemOp,
    output logic        Branch,
    output logic        BranchIsNE,
    output logic        Jump,
    output logic        JALR,
    output logic        UsePC,
    output logic        UseZero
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
        // Default values
        RegWrite   = 0;
        ALUSrc     = 0;
        ImmSrc     = 2'b00;
        ALUctrl    = 3'b000;
        ResultSrc  = 2'b00;
        MemWrite   = 0;
        MemOp      = 3'b010; // default = word
        Branch     = 0;
        BranchIsNE = 0;
        Jump       = 0;
        JALR       = 0;
        UsePC      = 0;
        UseZero    = 0;

        unique case (opcode)

            // -------------------------
            //        LOAD
            // -------------------------
            OP_LOAD: begin
                RegWrite  = 1;
                ALUSrc    = 1;
                ImmSrc    = 2'b00;       // I-type
                ALUctrl   = 3'b000;      // ADD
                ResultSrc = 2'b01;       // load data
                MemOp     = funct3;      // LB/LH/LW/LBU/LHU
            end

            // -------------------------
            //        STORE
            // -------------------------
            OP_STORE: begin
                ALUSrc    = 1;
                ImmSrc    = 2'b01;       // S-type
                ALUctrl   = 3'b000;      // ADD
                MemWrite  = 1;
                MemOp     = funct3;      // SB/SH/SW
            end

            // -------------------------
            //        BRANCH
            // -------------------------
            OP_BRANCH: begin
                ImmSrc    = 2'b10;       // B-type
                ALUctrl   = 3'b001;      // SUB
                Branch    = 1;

                case (funct3)
                    3'b000: BranchIsNE = 0; // BEQ
                    3'b001: BranchIsNE = 1; // BNE
                    default: BranchIsNE = 0;
                endcase
            end

            // -------------------------
            //      I-TYPE ALU
            // -------------------------
            OP_OPIMM: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ImmSrc   = 2'b00;

                case (funct3)
                    3'b000: ALUctrl = 3'b000; // ADDI
                    3'b111: ALUctrl = 3'b010; // ANDI
                    3'b110: ALUctrl = 3'b011; // ORI
                    3'b010: ALUctrl = 3'b100; // SLTI
                    default: ALUctrl = 3'b000;
                endcase
            end

            // -------------------------
            //      R-TYPE ALU
            // -------------------------
            OP_OP: begin
                RegWrite = 1;

                case ({funct7[5], funct3})
                    4'b0_000: ALUctrl = 3'b000; // ADD
                    4'b1_000: ALUctrl = 3'b001; // SUB
                    4'b0_111: ALUctrl = 3'b010; // AND
                    4'b0_110: ALUctrl = 3'b011; // OR
                    4'b0_010: ALUctrl = 3'b100; // SLT
                    default:  ALUctrl = 3'b000;
                endcase
            end

            // -------------------------
            //          JAL
            // -------------------------
            OP_JAL: begin
                RegWrite  = 1;
                ImmSrc    = 2'b11;      // J-type
                ResultSrc = 2'b10;      // PC+4
                Jump      = 1;
            end

            // -------------------------
            //          JALR
            // -------------------------
            OP_JALR: begin
                RegWrite  = 1;
                ALUSrc    = 1;
                ImmSrc    = 2'b00;      // I-type
                ALUctrl   = 3'b000;
                ResultSrc = 2'b10;      // PC+4
                Jump      = 1;
                JALR      = 1;
            end

            // -------------------------
            //           LUI
            // -------------------------
            OP_LUI: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ImmSrc   = 2'b11;        // U-type
                ALUctrl  = 3'b000;
                UseZero  = 1;
            end

            // -------------------------
            //          AUIPC
            // -------------------------
            OP_AUIPC: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ImmSrc   = 2'b11;        // U-type
                ALUctrl  = 3'b000;
                UsePC    = 1;
            end

        endcase
    end

endmodule
