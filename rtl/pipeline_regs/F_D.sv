module F_D #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic clr,
    input logic en,

    input logic [ADDRESS_WIDTH - 1:0] InstrF,
    input logic [DATA_WIDTH - 1:0] PCF,
    input logic [DATA_WIDTH - 1:0] PCPlus4F,
    input logic predict_taken_F,
    
    output logic [ADDRESS_WIDTH - 1:0] InstrD,
    output logic [DATA_WIDTH - 1:0] PCD,
    output logic [DATA_WIDTH - 1:0] PCPlus4D,
    output logic predict_taken_D
);

    always_ff @(posedge clk) begin
        if (clr) begin
            InstrD <= 32'h00000013;  //ADDI x0, x0, 0 (NOP)
            predict_taken_D <= 1'b0;  //clear prediction on flush
            // Don't update PC/PCPlus4 - keep old values for instruction moving from D to E
        end
        else if (en) begin
            InstrD <= InstrF;
            PCD <= PCF;
            PCPlus4D <= PCPlus4F;
            predict_taken_D <= predict_taken_F;
        end
    end
    
endmodule
