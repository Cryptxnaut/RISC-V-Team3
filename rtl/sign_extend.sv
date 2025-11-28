module sign_extend (
    input  logic [31:0] instr,
    input  logic [2:0]  ImmSrc,  // selects which immediate format to use
    output logic [31:0] ImmOp    // sign-extended 32-bit immediate
);

    always_comb begin
        case (ImmSrc)
            // I-type
            // imm[11:0] = instr[31:20]
            3'b000: ImmOp = {{21{instr[31]}}, instr[30:20]};

            // S-type
            // imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            3'b001: ImmOp = {{20{instr[31]}}, instr[31:25], instr[11:7]};


            // B-type
            // imm[12|10:5|4:1|11|0] = {instr[31], instr[30:25], instr[11:8], instr[7], 1'b0}
            3'b010: ImmOp = {{20{instr[31]}},
                             instr[7],
                             instr[30:25],
                             instr[11:8],
                             1'b0};

            //U-type, eg lui (fill the 12 lower bits by 0s)
            //imm[31:12] = instr[31:12] , imm[11:0]  = 0
            3'b011: ImmOp = {instr[31:12], {12{1'b0}}};

            //J-type eg jal (don't test yet)
            3'b100: ImmOp = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

            default: ImmOp = 32'b0;
        endcase
    end

endmodule