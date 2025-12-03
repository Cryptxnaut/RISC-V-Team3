module E_M #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input logic clk,
    input logic rst,

    input logic RegWriteE,
    input logic MemtoRegE,
    input logic MemWriteE,
    input logic BranchE,
    input logic ZeroE,
    input logic [DATA_WIDTH-1:0] ALUOutE,
    input logic [DATA_WIDTH-1:0] WriteDataE,
    input logic [ADDRESS_WIDTH-1:0] WriteRegE,
    input logic [DATA_WIDTH-1:0] PCBranchE,

    output logic RegWriteM,
    output logic MemtoRegM,
    output logic MemWriteM,
    output logic BranchM,
    output logic ZeroM,
    output logic [DATA_WIDTH-1:0] ALUOutM,
    output logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [ADDRESS_WIDTH-1:0] WriteRegM,
    output logic [DATA_WIDTH-1:0] PCBranchM
)

    always_ff @(posedge clk or posedge rst) begin
        if(rst) begin
            RegWriteM <= 1'b0;
            MemtoRegM <= 1'b0;
            MemWriteM <= 1'b0;
            BranchM <= 1'b0;
            ZeroM <= 1'b0;
            ALUOutM <= '0;
            WriteDataM <= '0;
            WriteRegM <= '0;
            PCBranchM <= '0;
        end 
        else begin
            RegWriteM <= RegWriteE;
            MemtoRegM <= MemtoRegE;
            MemWriteM <= MemWriteE;
            BranchM <= BranchE;
            ZeroM <= ZeroE;
            ALUOutM <= ALUOutE;
            WriteDataM <= WriteDataE;
            WriteRegM <= WriteRegE;
            PCBranchM <= PCBranchE;
        end

    end
endmodule

