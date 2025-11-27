module sign_extend #(
    parameter DATA_WIDTH = 32
)(

    input  logic [DATA_WIDTH-1:7] ImmSrc_i,
    input  logic [2:0]  ImmSrc,  // selects which immediate format to use
    output logic [DATA_WIDTH-1:0] ImmSrc_o    // sign-extended 32-bit immediate
);

    always_comb begin
        case (ImmSrc)
            // I-type
            // imm[11:0] = ImmSrc_i[31:20]
            3'b000: ImmSrc_o = {{21{ImmSrc_i[31]}}, ImmSrc_i[30:20]};

            // S-type
            // imm[11:5] = ImmSrc_i[31:25], imm[4:0] = ImmSrc_i[11:7]
            3'b001: ImmSrc_o = {{21{ImmSrc_i[31]}}, ImmSrc_i[30:25], ImmSrc_i[11:7]};

            // B-type
            // imm[12|10:5|4:1|11|0] = {ImmSrc_i[31], ImmSrc_i[30:25], ImmSrc_i[11:8], ImmSrc_i[7], 1'b0}
            3'b010: ImmSrc_o = {{20{ImmSrc_i[31]}},
                             ImmSrc_i[7],
                             ImmSrc_i[30:25],
                             ImmSrc_i[11:8],
                             1'b0};

            //U-type, eg lui (fill the 12 lower bits by 0s)
            //imm[31:12] = instr[31:12] , imm[11:0]  = 0
            3'b011: ImmSrc_o = {ImmSrc_i[31:12], {12{1'b0}}};

            //J-type eg jal (don't test yet)
            3'b100: ImmSrc_o = {{12{ImmSrc_i[31]}}, ImmSrc_i[19:12], ImmSrc_i[20], ImmSrc_i[30:21], 1'b0};

            default: ImmSrc_o = 32'b0;
        endcase
    end

endmodule