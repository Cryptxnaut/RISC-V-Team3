module res_mux #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD,
    input logic [ADDRESS_WIDTH-1:0] ALUResult,
    input logic ALUsrc,
    output logic [DATA_WIDTH-1:0] Result
);

    assign Result = ALUsrc ? RD : ALUResult;

endmodule
