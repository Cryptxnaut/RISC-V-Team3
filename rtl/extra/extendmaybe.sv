// extend.sv
`timescale 1ns/1ps

module extend #(
    parameter int XLEN = 32
) (
    input  logic [31:0] instr,      // full instruction word
    input  logic [2:0]  ImmSrc,     // select immediate format (3 bits)
    input  logic        ImmOp,      // 1 = sign-extend, 0 = zero-extend
    output logic [XLEN-1:0] imm_ext // extended immediate
);

    // imm format encodings (localparams for clarity)
    
    localparam I_TYPE = 3'd0;
    localparam S_TYPE = 3'd1;
    localparam B_TYPE = 3'd2;
    localparam U_TYPE = 3'd3;
    localparam J_TYPE = 3'd4;
    // add other encodings as needed

    // intermediate immediate assembled to its natural width before extension
    logic [31:0] imm_raw;       // we put assembled immediate here (right-aligned)

    always_comb begin
        // default
        imm_raw = 32'd0;

        case (ImmSrc)
            I_TYPE: begin
                // instr[31:20] is a signed 12-bit immediate
                imm_raw = {{20{instr[31]}}, instr[31:20]}; // sign-placed here only for clarity
            end

            S_TYPE: begin
                // imm[11:0] = instr[31:25] : instr[11:7]
                logic [11:0] s_imm;
                s_imm = {instr[31:25], instr[11:7]};
                imm_raw = {{20{s_imm[11]}}, s_imm};
            end

            B_TYPE: begin
                // branch imm: imm[12|10:5|4:1|11] (LSB implicit 0)
                logic [12:0] b_imm;
                b_imm = {instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}; // 13 bits (LSB zero)
                imm_raw = {{19{b_imm[12]}}, b_imm}; // 32-bit right-aligned sign-placed
            end

            U_TYPE: begin
                // U-type: imm[31:12] = instr[31:12], lower 12 bits zero
                imm_raw = {instr[31:12], 12'b0}; // already 32-bit aligned
            end

            J_TYPE: begin
                // J-type immediate: imm[20|10:1|11|19:12], LSB implicit 0
                logic [20:0] j_imm;
                j_imm = {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0}; // 21 bits
                imm_raw = {{11{j_imm[20]}}, j_imm};
            end

            default: begin
                imm_raw = 32'd0;
            end
        endcase

        // Now perform sign or zero extension to XLEN:
        if (XLEN == 32) begin
            // imm_raw already 32-bit; but respect ImmOp for zero-extension:
            if (ImmOp == 1'b1) begin
                imm_ext = imm_raw; // sign extended already for the signed cases
            end else begin
                // zero-extend: mask out sign-extended bits and zero-extend
                // For U_TYPE (already left-shifted) zero-extension makes sense too.
                // We must reconstruct the raw immediate *without sign bits* when zero-extending:
                case (ImmSrc)
                    I_TYPE: imm_ext = {{20{1'b0}}, instr[31:20]};
                    S_TYPE: imm_ext = {{20{1'b0}}, instr[31:25], instr[11:7]};
                    B_TYPE: imm_ext = {{19{1'b0}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
                    U_TYPE: imm_ext = {instr[31:12], 12'b0};
                    J_TYPE: imm_ext = {{11{1'b0}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
                    default: imm_ext = 0;
                endcase
            end
        end else begin
            // Generic XLEN support (>32). Build sign/zero extension from imm_raw[31]
            if (ImmOp == 1'b1) begin
                imm_ext = {{(XLEN-32){imm_raw[31]}}, imm_raw}; // sign-extend top bit of 32-bit assembled imm
            end else begin
                imm_ext = {{(XLEN-32){1'b0}}, imm_raw};
            end
        end
    end

endmodule
