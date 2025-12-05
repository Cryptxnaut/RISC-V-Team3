module res_mux #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD,
    input logic [DATA_WIDTH-1:0] ALUResult,
    input logic [DATA_WIDTH-1:0] PCPlus4,
    input logic [1:0] ALUsrc,
    output logic [DATA_WIDTH-1:0] Result
);

    always_comb begin
        case(ALUsrc)
            2'b00: Result = ALUResult;
            2'b01: Result = RD;
            2'b10: Result = PCPlus4;
            default: Result = '0;
        endcase
    end

endmodule
