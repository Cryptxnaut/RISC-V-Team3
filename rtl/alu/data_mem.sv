module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 1024,
    parameter BASE_ADDRESS = 32'h0001_0000,      // base address of data memory changed to start from 0
    parameter INIT_FILE  = "data.hex"
)(
    input logic clk,
    input logic MemWriteM,
    input logic [ADDRESS_WIDTH-1:0] ALUResultM,
    input logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [DATA_WIDTH-1:0] ReadDataM
);
    //internal memory, word array 
    logic [DATA_WIDTH-1:0] mem [0:MEMORY_SIZE-1];

    //local var number of bits to index memword entries. Ceiling of log2
    localparam MEM_ADDR_WIDTH = $clog2(MEMORY_SIZE); 

    //offset in bytes from base address
    wire [ADDRESS_WIDTH-1:0] offset = ALUResultM - BASE_ADDRESS;

    //converts byte offset to word index (32 bit so remove 2 LSBs)
    wire [MEM_ADDR_WIDTH-1:0] mem_index = offset[MEM_ADDR_WIDTH+1:2]; //word aligned

    always_ff @(posedge clk) begin
        if(MemWriteM) begin
            mem[mem_index] <= WriteDataM; // write data to memory
        end
    end

    // read data from memory
    always_comb begin
        ReadDataM = mem[mem_index];
    end
endmodule




    