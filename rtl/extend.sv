module extend #(
    parameter int DATA_OUT_WIDTH = 32
    ) (
    input logic [2:0] imm_src, //encodes immediate format (which instruction type)
    input logic imm_opp, //if 1: sign-extend, if 0: zero-extend
    input logic [31:0] instr, //full instruction from Instruction Memory
    output logic [DATA_OUT_WIDTH-1:0] imm_ext,
);
    typedef enum logic [2:0] {
        I_TYPE = 3'd0, 
        S_TYPE = 3'd1, 
        B_TYPE = 3'd2,
    } instr_type;

    logic [31:0] imm_raw;

    always_comb 

        imm_raw = 32'b0;

        case (imm_src)
            //I Type: 
            I_TYPE: begin
                imm_raw = instr[31:20];
            end

            S_TYPE: begin
                imm_raw = {instr[31:20], instr[11:7]}
            end

            B_TYPE: begin
                imm_raw = {[31], [7], [30:25], [11:8]}
            end

            default: imm_raw = 32'b0; //if the Instruction type is not supported or issue
        endcase
    
        always_comb begin
            case (imm_opp)      // <-- use input signal, NOT enum type
                1'b0: begin imm_ext = imm_raw; end

                1'b1: begin
                    imm_ext = {{(DATA_OUT_WIDTH - $bits(imm_raw)){imm_raw[$left(imm_raw)]}}, 
                                imm_raw};
                end
            endcase
        end
;

endmodule
