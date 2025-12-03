module M_W #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WRITE_WIDTH = 5
)(
    input logic clk,
    input logic rst,

    input logic RegWriteM,
    input logic MemtoRegM,
    input logic [ADDRESS_WIDTH-1:0] ALUOutM,
    input logic [DATA_WIDTH-1:0] ReadDataM,
    input logic [WRITE_WIDTH-1:0] WriteRegM,

    output logic RegWriteW,
    output logic MemtoRegW,
    output logic [ADDRESS_WIDTH-1:0] ALUOutW,
    output logic [DATA_WIDTH-1:0] ReadDataW,
    output logic [WRITE_WIDTH-1:0] WriteRegW
)

    always_ff @(posedge clk or posedge rst) begin
        if(rst) begin
            RegWriteW <= 1'b0;
            MemtoRegW <= 1'b0;
            ALUOutW <= '0;
            ReadDataW <= '0;
            WriteRegW <= '0;
        end 
        else begin
            RegWriteW <= RegWriteM;
            MemtoRegW <= MemtoRegM;
            ALUOutW <= ALUOutM;
            ReadDataW <= ReadDataM;
            WriteRegW <= WriteRegM;
        end

    end
endmodule
