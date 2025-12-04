module D_E #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,

    input logic [DATA_WIDTH-1:0] SrcAD,
    input logic [DATA_WIDTH-1:0] WriteDataD,
    input logic [4:0] RtD,
    input logic [4:0] RdD,
    input logic [DATA_WIDTH-1:0] SignImmD,
    input logic [DATA_WIDTH-1:0] PCPlus4D,

    input logic RegWriteD,
    input logic MemtoRegD,
    input logic MemWriteD,
    input logic BranchD,
    input logic [2:0] ALUControlD,
    input logic ALUSrcD,
    input logic RegDstD,

    output logic [DATA_WIDTH-1:0] SrcAE,
    output logic [DATA_WIDTH-1:0] WriteDataE,
    output logic [4:0] RtE,
    output logic [4:0] RdE,
    output logic [DATA_WIDTH-1:0] SignImmE,
    output logic [DATA_WIDTH-1:0] PCPlus4E,

    output logic RegWriteE,
    output logic MemtoRegE,
    output logic MemWriteE,
    output logic BranchE,
    output logic [2:0] ALUControlE,
    output logic ALUSrcE,
    output logic RegDstE
)

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            SrcAE <= 32'b0;
            WriteDataE <= 32'b0;
            RtE <= 5'b0;
            RdE <= 5'b0;
            SignImmE <= 32'b0;
            PCPlus4E <= 32'b0;

            RegWriteE <= 1'b0;
            MemtoRegE <= 1'b0;
            MemWriteE <= 1'b0;
            BranchE <= 1'b0;
            ALUControlE <= 3'b000;
            ALUSrcE <= 1'b0;
            RegDstE <= 1'b0;
        end
        else begin
            SrcAE <= SRcAD;
            WriteDataE <= WriteDataD;
            RtE <= RtD;
            RdE <= RdD;
            SignImmE <= SignImmD;
            PCPlus4E <= PCPlus4D;

            RegWriteE <= RegWriteD;
            MemtoRegE <= MemtoRegD;
            MemWriteE <= MemWriteD;
            BranchE <= BranchD;
            ALUControlE <= ALUControlD;
            ALUSrcE <= ALUSrcD;
            RegDstE <= RegDstD;
        end
    end
endmodule

