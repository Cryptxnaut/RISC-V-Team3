// Byte-addressed data memory for RISC-V CPU
// For this module, assume that mem file is read only. As in, we only read it to get base memory
// and then we use the memory inside mem datatype. There is no writing to the .mem file
// DATA MEM MUST BE BYTE ADDRESSED.

module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 131072,  // 128KB to accommodate data at 0x10000 + large datasets
    parameter BASE_ADDRESS = 32'h00010000, // Start of data memory region per memory map
    parameter INIT_FILE  = "data.hex"
)(
    input logic clk,
    input logic MemWriteM,
    input logic [ADDRESS_WIDTH-1:0] ALUResultM,
    input logic [DATA_WIDTH-1:0] WriteDataM,
    input logic [3:0] byte_en,
    output logic [DATA_WIDTH-1:0] ReadDataM
);

    // Memory, byte addressed
    logic [7:0] mem [0:MEMORY_SIZE-1];
    
    // Local var number of bits to index mem entries. Ceiling of log2
    localparam MEM_ADDR_WIDTH = $clog2(MEMORY_SIZE); 
    
    // Calculate byte address relative to base (cache passes full addresses like 0x10000)
    logic [MEM_ADDR_WIDTH-1:0] addr;
    assign addr = ALUResultM[MEM_ADDR_WIDTH-1:0] - BASE_ADDRESS[MEM_ADDR_WIDTH-1:0];

    // Initialize memory from file
    initial begin
        if (INIT_FILE != "") begin
            $display("Loading %s into data memory at base 0x%h", INIT_FILE, BASE_ADDRESS);
            $readmemh(INIT_FILE, mem); 
        end
    end

    // LOAD LOGIC - always read 4 bytes as a word
    // Cache handles byte/halfword extraction via byte enables
    always_comb begin
        ReadDataM = {
            mem[addr+3],
            mem[addr+2],
            mem[addr+1],
            mem[addr]
        };
    end

    // STORE LOGIC - respect byte enables
    always_ff @(posedge clk) begin
        if (MemWriteM) begin
            if (byte_en[0]) mem[addr]    <= WriteDataM[7:0];
            if (byte_en[1]) mem[addr+1]  <= WriteDataM[15:8];
            if (byte_en[2]) mem[addr+2]  <= WriteDataM[23:16];
            if (byte_en[3]) mem[addr+3]  <= WriteDataM[31:24];
        end
    end
    
endmodule
