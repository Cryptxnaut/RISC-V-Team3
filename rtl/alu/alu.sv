module alu#(
    parameter DATA_WIDTH = 32,
    parameter CONTROL_WIDTH = 3
)(
    input logic [DATA_WIDTH-1:0] ALUop1,
    input logic [DATA_WIDTH-1:0] ALUop2,
    input logic [CONTROL_WIDTH-1:0] ALUctrl,
    output logic [DATA_WIDTH-1:0] ALUout,
    output logic EQ
);

    always_comb begin
        case(ALUctrl)
            3'b000: ALUout = ALUop1 + ALUop2;
            3'b001: ALUout = ALUop1 - ALUop2;
            3'b010: ALUout = ALUop1 & ALUop2;
            3'b011: ALUout = ALUop1 | ALUop2;
            3'b100: ALUout = ($signed(ALUop1) < $signed(ALUop2)) ? 32'd1 : 32'd0;
            default: ALUout = 0;
        endcase
        EQ = (ALUop1 == ALUop2);
    end
endmodule
