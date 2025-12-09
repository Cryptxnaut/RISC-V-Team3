module top_memory #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter MEMORY_SIZE = 1024,
    parameter BASE_ADDRESS = 32'h0000_0000,
    parameter WRITE_WIDTH = 5
) (
    input logic clk,
    input logic rst,
    input logic [ADDRESS_WIDTH-1:0] ALUResultM_M,
    input logic [DATA_WIDTH-1:0] WriteDataM,
    input logic [4:0] RdM,
    input logic [DATA_WIDTH-1:0] PCPlus4M,

    input logic RegWriteM,
    input logic [1:0] ResultSrcM,
    input logic MemWriteM,
    input logic [3:0] ByteEnM, //from control unit

    output logic [ADDRESS_WIDTH-1:0] ALUResultM_E,
    output logic [DATA_WIDTH-1:0] ALUResultW,  //changed bit length
    output logic [DATA_WIDTH-1:0] ReadDataW,
    output logic [4:0] RdW,
    output logic [DATA_WIDTH-1:0] PCPlus4W,

    output logic RegWriteW,
    output logic [1:0] ResultSrcW,
    output logic [4:0] RdM_hu,
    output logic RegWriteM_hu  //fixed name

    output logic MemReadyM, //to hazard unit for stall
    output logic CacheHitM //for performance testing of design
);

    logic [DATA_WIDTH-1:0] ReadDataM;
    logic MemEnableM;

    assign ALUResultM_E = ALUResultM_M;
    assign RdM_hu = RdM;  //missing RdM_hu logic
    assign RegWriteM_hu = RegWriteM;

    //memory enables active when load or store
    assign MemEnableM = MemWriteM | ResultSrcM[0];

    data_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .MEMORY_SIZE(MEMORY_SIZE),
        .BASE_ADDRESS(BASE_ADDRESS)
    ) data_mem_inst (
        .clk(clk),
        .MemWriteM(mem_we & mem_req), //write only when cache req
        .ALUResultM(mem_addr),
        .WriteDataM(mem_wdata),
        .ReadDataM(mem_rdata)
    );


    //cache instance
    logic mem_req;
    logic mem_we;
    logic [ADDRESS_WIDTH-1:0] mem_addr;
    logic [DATA_WIDTH-1:0] mem_wdata;
    logic [3:0] mem_byte_en;
    logic mem_ready;
    logic [DATA_WIDTH-1:0] mem_rdata;

    data_cache #(
        .CACHE_BYTES(4096), // 4KB cache
        .LINE_BYTES(4),     // 4 bytes
        .ASSOC(2),          // 2-way set associative
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
    ) data_cache_inst (
        .clk(clk),
        .rst(rst),

        .cpu_valid(MemEnableM) //todo

        .cpu_addr(ALUResultM_M),
        .cpu_wdata(WriteDataM),
        .cpu_byte_en(ByteEnM), 
        .cpu_we(MemWriteM),
        .cpu_re(MemEnableM & ~MemWriteM), // read when not writing
        .cpu_rdata(ReadDataM),
        .cpu_ready(MemReadyM), 
        .cpu_hit(CacheHitM),

        //memory interfaces
        .mem_req(mem_req),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_byte_en(mem_byte_en),
        .mem_we(mem_we),
        .mem_rdata(mem_rdata),
        .mem_ready(mem_ready)

    );
    assign mem_ready = 1'b1; //instant memory



    M_W #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .WRITE_WIDTH(WRITE_WIDTH)
    ) M_W_inst (
        .clk(clk),
        .rst(rst),
        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .ALUResultM(ALUResultM_M),
        .ReadDataM(ReadDataM),
        .RdM(RdM),
        .PCPlus4M(PCPlus4M),
        .RegWriteW(RegWriteW),
        .ResultSrcW(ResultSrcW),
        .ALUResultW(ALUResultW),
        .ReadDataW(ReadDataW),
        .RdW(RdW),
        .PCPlus4W(PCPlus4W)
    );

endmodule
