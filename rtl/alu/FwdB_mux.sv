module FwdB_mux #(
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD2E,
    input logic [DATA_WIDTH-1:0] ResultW,
    input logic [DATA_WIDTH-1:0] ALUResultM,
    input logic [1:0] ForwardBE,
    output logic [DATA_WIDTH-1:0] WriteDataE
);

    always_comb begin
        case(ForwardBE)
            2'b00: WriteDataE = RD2E;
            2'b01: WriteDataE = ResultW;
            2'b10: WriteDataE = ALUResultM;
            default: WriteDataE = '0;
        endcase
    end
endmodule
