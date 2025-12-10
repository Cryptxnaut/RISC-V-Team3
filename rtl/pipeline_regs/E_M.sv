module E_M #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WRITE_WIDTH = 5
)(
    input logic clk,
    input logic rst,
    input logic en, //enable signal to stall M stage

    input logic RegWriteE,
    input logic [1:0]ResultSrcE,
    input logic MemWriteE,
    input logic [DATA_WIDTH-1:0] ALUResultE,
    input logic [DATA_WIDTH-1:0] WriteDataE,
    input logic [WRITE_WIDTH-1:0] RdE,
    input logic [DATA_WIDTH-1:0] PCPlus4E,
    input logic [3:0] ByteEnE, //

    output logic RegWriteM,
    output logic [1:0]ResultSrcM,
    output logic MemWriteM,
    output logic [DATA_WIDTH-1:0] ALUResultM,
    output logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [WRITE_WIDTH-1:0] RdM,
    output logic [DATA_WIDTH-1:0] PCPlus4M,
    output logic [3:0] ByteEnM
);

    always_ff @(posedge clk) begin
        if(rst) begin
            RegWriteM <= 1'b0;
            ResultSrcM <= 2'b00;
            MemWriteM <= 1'b0;
            ALUResultM <= '0;
            WriteDataM <= '0;
            RdM <= '0;
            PCPlus4M <= '0;
            ByteEnM <= 4'b1111;
        end 
        else begin
            if(en) begin
                RegWriteM <= RegWriteE;
                ResultSrcM <= ResultSrcE;
                MemWriteM <= MemWriteE;
                ALUResultM <= ALUResultE;
                WriteDataM <= WriteDataE;
                RdM <= RdE;
                PCPlus4M <= PCPlus4E;
                ByteEnM <= ByteEnE;
            end
        end

    end
endmodule
