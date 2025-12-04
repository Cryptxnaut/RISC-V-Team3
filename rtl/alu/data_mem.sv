//for this module, assume that mem file is read only. As in, we only read it to get base memory
//and then we use the memory inside mem datatype. There is no writing to the .mem file

module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 1024,
    parameter BASE_ADDRESS = 32'h0001_FFFF,
    parameter INIT_FILE  = "../rtl/alu/data_mem.mem"
)(
    input logic clk,
    input logic WE,
    input logic [ADDRESS_WIDTH-1:0] ALUResult,
    input logic [DATA_WIDTH-1:0] WD,
    output logic [DATA_WIDTH-1:0] RD,
);
    //internal memory, word array 
    logic [DATA_WIDTH-1:0] mem [0:MEMORY_SIZE-1];
    //local var number of bits to index memword entries. Ceiling of log2
    localparam MEM_ADDR_WIDTH = $clog2(MEMORY_SIZE); 
    //wire for memory index
    initial begin
        $display("Loading the .mem program into instruction memory...");
        $readmemh(INIT_FILE, mem); 

    end

    wire [ADDRESS_WIDTH-1:0] offset = ALUResult - BASE_ADDRESS;
    wire [MEM_ADDR_WIDTH-1:0] mem_index = offset[MEM_ADDR_WIDTH+1:2]; //word aligned

    always_ff @(posedge clk) begin
        if(WE) begin
            mem[mem_index] <= WD;
        end
    end

    always_comb begin
        if (mem_index >= MEMORY_SIZE) begin
            RD = '0;  // or some error value
        end else begin
            RD = mem[mem_index];
        end

    end
endmodule



    