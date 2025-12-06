module alu#(
    parameter DATA_WIDTH = 32,
    parameter CONTROL_WIDTH = 3
)(
    input logic [DATA_WIDTH-1:0] SrcAE,             // first ALU operand
    input logic [DATA_WIDTH-1:0] SrcBE,             // second ALU operand
    input logic [CONTROL_WIDTH-1:0] ALUControlE,    // ALU control signal
    output logic [DATA_WIDTH-1:0] ALUResultE,       // ALU output
    output logic ZeroE                              // equality flag 1 if ALUop1 == ALUop2
);

    always_comb begin
        case(ALUControlE)
            3'b000: ALUResultE = SrcAE + SrcBE; // add
            3'b001: ALUResultE = SrcAE - SrcBE; // subtract
            3'b010: ALUResultE = SrcAE & SrcBE; // bitwise and
            3'b011: ALUResultE = SrcAE | SrcBE; // bitwise or
            // signed less than: set to 1 if SrcAE < SrcBE, else 0
            3'b100: ALUResultE = ($signed(SrcAE) < $signed(SrcBE)) ? 32'd1 : 32'd0;
            default: ALUResultE = 0; //default
        endcase
        //ZeroE signal for branch if equal logic in control unit
        ZeroE = (SrcAE == SrcBE);
    end
endmodule
