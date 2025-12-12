// rtl/pipeline_regs/D_E.sv
module D_E #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,
    input logic clr,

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
    input  logic JalrD,
    input logic BranchD,
    input  logic BranchIsNE_D,
    input logic [2:0] ALUControlD,
    input logic ALUSrcD,
    input logic [1:0] ALUOp1SrcD,
    input logic [2:0] funct3D,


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
    output logic JalrE,
    output logic BranchE,
    output logic BranchIsNE_E,
    output logic [2:0] ALUControlE,
    output logic ALUSrcE,
    output logic [1:0] ALUOp1SrcE,
    output logic [2:0] funct3E
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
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
            JalrE <= 1'b0;
            BranchE <= 1'b0;
            BranchIsNE_E <= 1'b0;
            ALUControlE <= 3'b000;
            ALUSrcE <= 1'b0;
            ALUOp1SrcE <= 2'b00;
            funct3E <= 3'b000;
        end
        else if (clr) begin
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
            JalrE <= 1'b0;
            BranchE <= 1'b0;
            BranchIsNE_E <= 1'b0;
            ALUControlE <= 3'b000;
            ALUSrcE <= 1'b0;
            ALUOp1SrcE <= 2'b00;
            funct3E <= 3'b000;
        end
        else begin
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
            JalrE <= JalrD;
            BranchE <= BranchD;
            BranchIsNE_E <= BranchIsNE_D;
            ALUControlE <= ALUControlD;
            ALUSrcE <= ALUSrcD;
            ALUOp1SrcE <= ALUOp1SrcD;
            funct3E <= funct3D;
        end
    end
endmodule

/*
normal register transfer on rising clock
set clr = 0
set InstrD = 0xAAAA_BBBB
set PCPlus4D = 0x1004
set RD1D = 0x11
set RD2D = 0x22
set Rs1D = 5
set Rs2D = 6
set RdD = 7
set RegWriteD = 1

tick clock ↑


EXPECT InstrE == InstrD
EXPECT PCPlus4E == PCPlus4D
EXPECT RD1E == RD1D
EXPECT RD2E == RD2D
EXPECT Rs1E == Rs1D
EXPECT Rs2E == Rs2D
EXPECT RdE == RdD
EXPECT RegWriteE == 1




Test: flush clears everything
set clr = 1

tick clock ↑

EXPECT InstrE == 0
EXPECT PCPlus4E == 0
EXPECT RD1E == 0
EXPECT RD2E == 0
EXPECT Rs1E == 0
EXPECT Rs2E == 0
EXPECT RdE == 0
EXPECT RegWriteE == 0



3. Test: no update when clr=1
set new input values (random)
set clr = 1

tick clock ↑

EXPECT outputs still == 0


4. Test: second cycle update
set clr = 0
set new InstrD = 0x1234_5678
...

tick clock ↑

EXPECT InstrE == new InstrD
...
*/
