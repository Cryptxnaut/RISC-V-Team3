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
    input logic [WRITE_WIDTH-1:0] Rs1D,
    input logic [WRITE_WIDTH-1:0] Rs2D,
    input logic [WRITE_WIDTH-1:0] RdE,
    input logic PCSrcE,
    input logic ResultSrcE_isLoad,  //edited name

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

    // ForwardA
    always_comb begin
        if(((Rs1E == RdM) && RegWriteM) && (Rs1E != 0)) begin
            ForwardAE = 2'b10;
        end
        else if(((Rs1E == RdW) && RegWriteW) && (Rs1E != 0)) begin
            ForwardAE = 2'b01;
        end
        else begin
            ForwardAE = 2'b00;
        end
    end

    // ForwardB
    always_comb begin
        if(((Rs2E == RdM) && RegWriteM) && (Rs2E != 0)) begin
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
    assign cacheStall = MemEnableM & ~MemReadyM; //cache is not ready
    
    //combine stalls - no delayed logic, accept simultaneous advancement
    assign StallF = lwStall | cacheStall;
    assign StallD = lwStall | cacheStall;
    assign StallE = cacheStall;  //also stall E during cache operations
    assign StallM = cacheStall;

    //flush when a branch is taken or load creates a bubble (cache stalls don't flush)
    assign FlushD = PCSrcE;
    assign FlushE = (lwStall & ~cacheStall) | PCSrcE;  //shouldnt flush E on cache stall or when both lw and cache stall
    
endmodule
