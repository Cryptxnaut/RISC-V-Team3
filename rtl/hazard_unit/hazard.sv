module hazard #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter WRITE_WIDTH = 5
)(
    input logic clk,
    input logic rst,
    input logic [WRITE_WIDTH-1:0] Rs1E,
    input logic [WRITE_WIDTH-1:0] Rs2E,
    input logic [WRITE_WIDTH-1:0] RdM,
    input logic [WRITE_WIDTH-1:0] RdW,
    input logic RegWriteM,
    input logic RegWriteW,
    input logic MemWriteM,  //shouldnt forward from M stage during stores
    input logic [1:0] ResultSrcM,  //to identify loads (00=ALU, 01=load)
    input logic [WRITE_WIDTH-1:0] Rs1D,
    input logic [WRITE_WIDTH-1:0] Rs2D,
    input logic [WRITE_WIDTH-1:0] RdE,
    input logic PCSrcE,
    input logic JumpE,  //to distinguish jumps from branches
    input logic JumpD,  //jump in decode stage
    input logic ResultSrcE_isLoad,  //edited name
    input logic BranchD,  //branch in decode stage
    input logic branch_mispredicted_E,  //misprediction signal from execute

    //cache stall input
    input logic MemEnableM, //mem access is activve
    input logic MemReadyM, //cache is ready signal from data_cache 

    output logic [1:0] ForwardAE,
    output logic [1:0] ForwardBE,
    output logic StallF,
    output logic StallD,
    output logic StallE, //stall Execute during cache operations
    output logic StallM, //stall M and later stages during cache access
    output logic FlushE,
    output logic FlushD
);

    // ForwardA - Don't forward from M for loads (ALUResultM is address, not data)
    logic ResultSrcM_isLoad;
    assign ResultSrcM_isLoad = ResultSrcM[0];
    
    always_comb begin
        if(((Rs1E == RdM) && RegWriteM && !ResultSrcM_isLoad) && (Rs1E != 0)) begin
            ForwardAE = 2'b10;
        end
        else if(((Rs1E == RdW) && RegWriteW) && (Rs1E != 0)) begin
            ForwardAE = 2'b01;
        end
        else begin
            ForwardAE = 2'b00;
        end
    end

    // ForwardB - Don't forward from M for loads (ALUResultM is address, not data)
    always_comb begin
        if(((Rs2E == RdM) && RegWriteM && !ResultSrcM_isLoad) && (Rs2E != 0)) begin
            ForwardBE = 2'b10;
        end
        else if(((Rs2E == RdW) && RegWriteW) && (Rs2E != 0)) begin
            ForwardBE = 2'b01;
        end
        else begin
            ForwardBE = 2'b00;
        end
    end

    logic lwStall;
    //stall when load hazard occurs
    assign lwStall = ResultSrcE_isLoad && ((RdE == Rs1D) || (RdE == Rs2D));

    //cache stall - cache is busy
    logic cacheStall;
    assign cacheStall = MemEnableM & ~MemReadyM;
    
    //combine stalls
    assign StallF = lwStall | cacheStall;
    assign StallD = lwStall | cacheStall;
    assign StallE = cacheStall;
    assign StallM = cacheStall;

    //flush logic
    //always flush on misprediction (wrong direction predicted)
    //also flush when PC actually changes (PCSrcE), even if predicted correctly
    //don't flush during cache stalls
    assign FlushD = PCSrcE & ~cacheStall;  
    assign FlushE = (lwStall & ~cacheStall) | (PCSrcE & ~cacheStall);
    
endmodule
