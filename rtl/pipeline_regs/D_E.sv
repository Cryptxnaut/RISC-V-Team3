// rtl/pipeline_regs/D_E.sv
module D_E (
    //pipeline regs
    //inputs to D stage
    input  logic clk,
    input  logic clr,
    input  logic [31:0] InstrD,
    input  logic [31:0] PCPlus4D,
    input  logic [31:0] RD1D,
    input  logic [31:0] RD2D,
    input  logic [4:0]  Rs1D,
    input  logic [4:0]  Rs2D,
    input  logic [4:0]  RdD,
    input  logic RegWriteD

    //outputs to E stage
    output logic [31:0] InstrE;
    output logic [31:0] PCPlus4E;
    output logic [31:0] RD1E;
    output logic [31:0] RD2E;
    output logic [4:0]  Rs1E;
    output logic [4:0]  Rs2E;
    output logic [4:0]  RdE;
    output logic        RegWriteE;
);

    always @(posedge clk or posedge clr) begin
        if (clr) begin
            InstrE    <= 0;
            PCPlus4E  <= 0;
            RD1E      <= 0;
            RD2E      <= 0;
            Rs1E      <= 0;
            Rs2E      <= 0;
            RdE       <= 0;
            RegWriteE <= 0;
        end else begin
            InstrE    <= InstrD;
            PCPlus4E  <= PCPlus4D;
            RD1E      <= RD1D;
            RD2E      <= RD2D;
            Rs1E      <= Rs1D;
            Rs2E      <= Rs2D;
            RdE       <= RdD;
            RegWriteE <= RegWriteD;
        end
    end

endmodule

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