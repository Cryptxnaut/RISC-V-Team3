module res_mux #(
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD,
    input logic [DATA_WIDTH-1:0] ALUResult,
    input logic [DATA_WIDTH-1:0] PC_plus_4,
    input logic [1:0] ResultSrc,
    output logic [DATA_WIDTH-1:0] Result
);

    always_comb begin
        case(ResultSrc)
            2'b00: Result = ALUResult;
            2'b01: Result = RD;
            2'b10: Result = PC_plus_4;
            default: Result = ALUResult;
        endcase
    end


endmodule

