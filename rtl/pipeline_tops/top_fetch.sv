module top_fetch #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,
    input logic PCSrcE,
    input logic [DATA_WIDTH - 1:0] PCTargetE,
    input logic StallF,
    input logic StallD,
    input logic FlushD,
    
    //branch prediction inputs (from execute stage for updates)
    input logic is_branch_E,
    input logic [DATA_WIDTH-1:0] PC_E,
    input logic branch_taken_E,
    input logic branch_resolved_E,
    
    //branch prediction outputs
    output logic predict_taken_F,
    output logic predict_taken_D,

    output logic [ADDRESS_WIDTH-1:0] InstrD,
    output logic [DATA_WIDTH-1:0] PCD,
    output logic [DATA_WIDTH-1:0] PCPlus4D  //added in appropriate bit lengths
);

    logic [DATA_WIDTH - 1:0] InstrF;
    logic [DATA_WIDTH - 1:0] PCF;
    logic [DATA_WIDTH - 1:0] PCPlus4F;
    
    //Branch predictor
    branch_predictor #(
        .BUFFER_SIZE(256),
        .INDEX_BITS(8)
    ) branch_pred_inst (
        .clk(clk),
        .rst(rst),
        .PC_F(PCF),
        .predict_taken_F(predict_taken_F),
        .is_branch_E(is_branch_E),
        .PC_E(PC_E),
        .branch_taken_E(branch_taken_E),
        .branch_resolved_E(branch_resolved_E)
    );

    pc #(
        .DATA_WIDTH(DATA_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .en(~StallF),
        .PCsrc(PCSrcE),
        .PCBranch(PCTargetE),
        .PCPlus4(PCPlus4F),
        .PC(PCF)
    );

    instr_mem instr_mem_inst (
        .A(PCF),
        .RD(InstrF)
    );

    F_D #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) F_D_reg (
        .clk(clk),
        .clr(FlushD),
        .en(~StallF),
        .InstrF(InstrF),
        .PCF(PCF),
        .PCPlus4F(PCPlus4F),
        .predict_taken_F(predict_taken_F),
        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D),
        .predict_taken_D(predict_taken_D)
    );

endmodule

