//for this module, assume that mem file is read only. As in, we only read it to get base memory
//and then we use the memory inside mem datatype. There is no writing to the .mem file
//DATA MEM MUST BE BYTE ADRESSED.

//ADD OFFSET FOR INCORRECT ACCESSING MAYBE.

module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 131072,  // 128KB to accommodate data at 0x10000 + large datasets
    parameter BASE_ADDRESS = 32'h0001_FFFF,
    parameter INIT_FILE  = "data.hex"
)(
    input logic clk,
    input logic WE,
    input logic [ADDRESS_WIDTH-1:0] ALUResult,
    input logic [2:0] MemOp, //needed to determine whether we store or load a byte or word
    input logic [DATA_WIDTH-1:0] WD,
    output logic [DATA_WIDTH-1:0] RD
);

    //memory, byte adressed
    logic [7:0] mem [0:MEMORY_SIZE-1];
    //local var number of bits to index memword entries. Ceiling of log2
    localparam MEM_ADDR_WIDTH = $clog2(MEMORY_SIZE); 
    logic [MEM_ADDR_WIDTH-1:0] addr;
    assign addr = ALUResult[MEM_ADDR_WIDTH-1:0];

    initial begin
        if (INIT_FILE != "") begin
            $display("Loading the .mem program into instruction memory...");
            $readmemh(INIT_FILE, mem); 
        end
    end


    //LOAD LOGIC ---
    logic [31:0] loaded_word;

    always_comb begin
        //read 4 bytes
        loaded_word = {
            mem[addr+3],
            mem[addr+2],
            mem[addr+1],
            mem[addr]
        };
        
        case (MemOp)
            3'b000: RD = {{24{loaded_word[7]}}, loaded_word[7:0]}; //LB load: load a single byte from mem into reg with sign extension!
            3'b001: RD = {{16{loaded_word[15]}}, loaded_word[15:0]}; //LH load: load halfword (2 bytes) with sign extend
            3'b010: RD = loaded_word; //LW
            3'b100: RD = {24'b0, loaded_word[7:0]}; //LBU : load byte UNSIGNED
            3'b101: RD = {16'b0, loaded_word[15:0]}; //LHU: load halfword UNSIGNED
            default: RD = 32'b0;
        endcase
    end

    //STORE LOGIC ---
    always_ff @(posedge clk) begin
        if (WE) begin
            case (MemOp)
                3'b000: mem[addr]      <= WD[7:0]; //Store Byte
                3'b001: begin
                    mem[addr]          <= WD[7:0];
                    mem[addr+1]        <= WD[15:8];
                    //SH: store halfword
                end
                3'b010: begin 
                    mem[addr]          <= WD[7:0];
                    mem[addr+1]          <= WD[15:8];
                    mem[addr+2]          <= WD[23:16];
                    mem[addr+3]          <= WD[31:24];
                    //SW: store word
                end
            endcase
        end
    end
endmodule



    
