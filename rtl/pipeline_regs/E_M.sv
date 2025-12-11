module E_M #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WRITE_WIDTH = 5
)(
    input logic clk,
    input logic rst,

    input logic RegWriteE,
    input logic [1:0]ResultSrcE,
    input logic MemWriteE,
    input  logic [2:0] MemOpE,
    input logic [DATA_WIDTH-1:0] ALUResultE,
    input logic [DATA_WIDTH-1:0] WriteDataE,
    input logic [WRITE_WIDTH-1:0] RdE,
    input logic [DATA_WIDTH-1:0] PCPlus4E,

    output logic RegWriteM,
    output logic [1:0]ResultSrcM,
    output logic MemWriteM,
    output logic [2:0] MemOpM,
    output logic [DATA_WIDTH-1:0] ALUResultM,
    output logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [WRITE_WIDTH-1:0] RdM,
    output logic [DATA_WIDTH-1:0] PCPlus4M
);

    always_ff @(posedge clk or posedge rst) begin
        if(rst) begin
            RegWriteM <= 1'b0;
            ResultSrcM <= 2'b00;
            MemWriteM <= 1'b0;
            MemOpM <= 3'b000;
            ALUResultM <= '0;
            WriteDataM <= '0;
            RdM <= '0;
            PCPlus4M <= '0;
        end 
        else begin
            RegWriteM <= RegWriteE;
            ResultSrcM <= ResultSrcE;
            MemWriteM <= MemWriteE;
            MemOpM <= MemOpE;
            ALUResultM <= ALUResultE;
            WriteDataM <= WriteDataE;
            RdM <= RdE;
            PCPlus4M <= PCPlus4E;
        end

    end
endmodule
