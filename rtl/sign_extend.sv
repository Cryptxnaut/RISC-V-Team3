module sign_extend (
    input  logic [31:0] instr,git 
    input  logic [1:0]  ImmSrc,  // selects which immediate format to use
    output logic [31:0] ImmOp    // sign-extended 32-bit immediate
);

    always_comb begin
        case (ImmSrc)
            // I-type
            // imm[11:0] = instr[31:20]
            2'b00: ImmOp = {{20{instr[31]}}, instr[31:20]};

            // S-type
            // imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            2'b01: ImmOp = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type
            // imm[12|10:5|4:1|11|0] = {instr[31], instr[30:25], instr[11:8], instr[7], 1'b0}
            2'b10: ImmOp = {{19{instr[31]}},
                             instr[31],
                             instr[7],
                             instr[30:25],
                             instr[11:8],
                             1'b0};

            default: ImmOp = 32'b0;
        endcase
    end

endmodule
