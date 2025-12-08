module data_cache #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter CACHE_BYTES = 4096,  //total cache capacity
    parameter LINE_BYTES = 4,  //bytes per cache line (1 word)
    parameter ASSOC = 2  //2-way set associative
)(
    input logic clk,
    input logic rst, //active low reset
    //CPU 
    input logic cpu_valid, //request is valid from mem stage
    input logic [ADDRESS_WIDTH-1:0] cpu_addr, //byte address from CPU(ALU res)
    input logic [DATA_WIDTH-1:0] cpu_wdata, //store data
    input logic [3:0] cpu_byte_en, //which bytes to write 0001 - byte0, ... 1111 - all
    input logic cpu_we, //write enable
    input logic cpu_re, //read enable use separate to detect illegal req e.g we = 1 re = 1
    
    output logic cpu_ready, //cache ready signal to CPU
    output logic [DATA_WIDTH-1:0] cpu_rdata, //load data to CPU
    output logic cpu_hit, //cache hit signal to CPU

    //memory
    input logic mem_ready, //memory ready signal
    input logic [DATA_WIDTH-1:0] mem_rdata, //data from memory
    output logic mem_req, //memory request signal
    output logic mem_we, //memory write enable 1 - write, 0- read
    output logic [ADDRESS_WIDTH-1:0] mem_addr, //memory address
    output logic [DATA_WIDTH-1:0] mem_wdata, //data to memory
    output logic [3:0] mem_byte_en  //which bytes to write to memory
);

    //local parameters
    localparam NUM_LINES = CACHE_BYTES / LINE_BYTES; //number of cache lines
    localparam NUM_SETS = NUM_LINES / ASSOC; //number of sets
    localparam INDEX_BITS = $clog2(NUM_SETS); //number of index bits
    localparam OFFSET_BITS = $clog2(LINE_BYTES); //number of offset bits
    localparam TAG_BITS = ADDRESS_WIDTH - INDEX_BITS - OFFSET_BITS; //number of tag bits

endmodule

