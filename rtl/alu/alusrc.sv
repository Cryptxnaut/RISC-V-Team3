module alusrc #(
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] WriteDataE,    // second operand from register file
    input logic [DATA_WIDTH-1:0] ImmExtE,       // immediate operand
    input logic ALUSrcE,                        // ALU source select
    output logic [DATA_WIDTH-1:0] SrcBE
);

    // if ALUSrcE is 1, select immediate operand, else select register operand
    assign SrcBE = ALUSrcE ? ImmExtE : WriteDataE;

endmodule

