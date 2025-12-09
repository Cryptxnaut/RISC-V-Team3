module F_D #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,
    input logic clr,
    input logic en,

    input logic [ADDRESS_WIDTH - 1:0] InstrF,
    input logic [DATA_WIDTH - 1:0] PCF,
    input logic [DATA_WIDTH - 1:0] PCPlus4F,
    output logic [ADDRESS_WIDTH - 1:0] InstrD,
    output logic [DATA_WIDTH - 1:0] PCD,
    output logic [DATA_WIDTH - 1:0] PCPlus4D
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            //asynchronous reset
            InstrD <= 32'h00000013;  // ADDI x0, x0, 0
            PCPlus4D <= 32'b0;
            PCD <= 32'b0;
        end
        else if (clr) begin
            InstrD <= 32'h00000013;  // ADDI x0, x0, 0
            PCPlus4D <= 32'b0;
            PCD <= 32'b0;
        end
        else if (en) begin
            InstrD <= InstrF;
            PCD <= PCF;
            PCPlus4D <= PCPlus4F;
        end
    end
endmodule
