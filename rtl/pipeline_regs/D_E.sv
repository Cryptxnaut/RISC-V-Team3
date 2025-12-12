// rtl/pipeline_regs/D_E.sv
module D_E #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic clr,
    input logic en,  //enable signal don't latch when stalled

    input logic [4:0] Rs1D,
    input logic [4:0] Rs2D,
    input logic [DATA_WIDTH-1:0] RD1D,
    input logic [DATA_WIDTH-1:0] RD2D,
    input logic [DATA_WIDTH-1:0] PCD,
    input logic [4:0] RdD,
    input logic [DATA_WIDTH-1:0] ImmExtD,
    input logic [DATA_WIDTH-1:0] PCPlus4D,

    input logic RegWriteD,
    input logic [1:0] ResultSrcD,  //changed bit length
    input logic MemWriteD,
    input logic JumpD,
    input logic BranchD,
    input  logic BranchIsNE_D,
    input logic [2:0] ALUControlD,
    input logic ALUSrcD,
    input logic [3:0] ByteEnD, //added ByteEn
    input logic predict_taken_D,

    output logic [4:0] Rs1E,
    output logic [4:0] Rs2E,
    output logic [DATA_WIDTH-1:0] RD1E,
    output logic [DATA_WIDTH-1:0] RD2E,
    output logic [DATA_WIDTH-1:0] PCE,
    output logic [4:0] RdE,
    output logic [DATA_WIDTH-1:0] ImmExtE,
    output logic [DATA_WIDTH-1:0] PCPlus4E,

    output logic RegWriteE,
    output logic [1:0] ResultSrcE,  //changed bit length
    output logic MemWriteE,
    output logic JumpE,
    output logic BranchE,
    output logic BranchIsNE_E,
    output logic [2:0] ALUControlE,
    output logic ALUSrcE,
    output logic [3:0] ByteEnE, //added
    output logic predict_taken_E
);

    always_ff @(posedge clk) begin //sync enable
        if (clr) begin
            Rs1E <= 5'b0;
            Rs2E <= 5'b0;
            RD1E <= 32'b0;
            RD2E <= 32'b0;
            PCE <= 32'b0;
            RdE <= 5'b0;
            ImmExtE <= 32'b0;
            PCPlus4E <= 32'b0;

            RegWriteE <= 1'b0;
            ResultSrcE <= 2'b00;  //changed bit length
            MemWriteE <= 1'b0;
            JumpE <= 1'b0;
            BranchE <= 1'b0;
            BranchIsNE_E <= 1'b0;
            ALUControlE <= 3'b000;
            ALUSrcE <= 1'b0;
            ByteEnE <= 4'b1111; //
            predict_taken_E <= 1'b0;
        end
        else if (en) begin //enable
            Rs1E <= Rs1D;
            Rs2E <= Rs2D;
            RD1E <= RD1D;
            RD2E <= RD2D;
            PCE <= PCD;
            RdE <= RdD;
            ImmExtE <= ImmExtD;
            PCPlus4E <= PCPlus4D;

            RegWriteE <= RegWriteD;
            ResultSrcE <= ResultSrcD;
            MemWriteE <= MemWriteD;
            JumpE <= JumpD;
            BranchE <= BranchD;
            BranchIsNE_E <= BranchIsNE_D;
            ALUControlE <= ALUControlD;
            ALUSrcE <= ALUSrcD;
            ByteEnE <= ByteEnD; //added 
            predict_taken_E <= predict_taken_D;
        end
    end
endmodule
