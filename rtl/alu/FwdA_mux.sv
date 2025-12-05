module FwdA_mux #(
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD1E,
    input logic [DATA_WIDTH-1:0] ResultW,
    input logic [DATA_WIDTH-1:0] ALUResultM,
    input logic [1:0] ForwardAE,
    output logic [DATA_WIDTH-1:0] SrcAE
);

    always_comb begin
        case(ForwardAE)
            2'b00: SrcAE = RD1E;
            2'b01: SrcAE = ResultW;
            2'b10: SrcAE = ALUResultM;
            default: SrcAE = '0;
        endcase
    end

endmodule