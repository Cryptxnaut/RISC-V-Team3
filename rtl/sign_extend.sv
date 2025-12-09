module sign_extend (
    input  logic [31:0] instr,
    input  logic [1:0]  ImmSrc,
    output logic [31:0] ImmOp
);

    logic [6:0] opcode;
    assign opcode = instr[6:0];

    always_comb begin
        case (ImmSrc)

            // I-type: imm[11:0] = instr[31:20]
            2'b00:  ImmOp = {{20{instr[31]}}, instr[31:20]};

            // S-type: imm[11:5]=instr[31:25], imm[4:0]=instr[11:7]
            2'b01:  ImmOp = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type: imm = {instr[31], instr[7], instr[30:25], instr[11:8], 0}
            2'b10:  ImmOp = {{19{instr[31]}},
                             instr[31],
                             instr[7],
                             instr[30:25],
                             instr[11:8],
                             1'b0};

            // U-type OR J-type depending on opcode
            2'b11: begin
                case (opcode)
                    7'b0110111,   // LUI: load upper immediate. 12 LSB 0 extend
                    7'b0010111:   // AUIPC: add upper immediate to PC eg auipc rd, upimm. 12 LSB 0 extend
                        ImmOp = { instr[31:12], 12'b0 };  // U-type

                    7'b1101111:   // JAL: jump and link
                        ImmOp = {{12{instr[31]}},        // J-type
                                 instr[19:12],
                                 instr[20],
                                 instr[30:21],
                                 1'b0};

                    default:
                        ImmOp = 32'b0;
                endcase
            end

            default: ImmOp = 32'b0;
        endcase
    end

endmodule

