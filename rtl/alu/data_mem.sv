module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 1024,
    parameter BASE_ADDRESS = 32'h0001_0000,      // base address of data memory changed to start from 0
    parameter INIT_FILE  = "data.hex"
)(
    input logic clk,
    input logic MemWriteM,
    input logic [2:0] funct3M, //determines byte/half/word access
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
    
    // Byte offset within the word (bits [1:0] of address)
    wire [1:0] byte_offset = offset[1:0];

    // Load the init file if provided
    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, mem);
        end
    end

    //Write logic handle byte, halfword, and word writes
    always_ff @(posedge clk) begin
        if(MemWriteM) begin
            case(funct3M)
                3'b000: begin //SB - store byte
                    case(byte_offset)
                        2'b00: mem[mem_index][7:0]   <= WriteDataM[7:0];
                        2'b01: mem[mem_index][15:8]  <= WriteDataM[7:0];
                        2'b10: mem[mem_index][23:16] <= WriteDataM[7:0];
                        2'b11: mem[mem_index][31:24] <= WriteDataM[7:0];
                    endcase
                end
                3'b001: begin //SH - store halfword
                    case(byte_offset[1])
                        1'b0: mem[mem_index][15:0]  <= WriteDataM[15:0];
                        1'b1: mem[mem_index][31:16] <= WriteDataM[15:0];
                    endcase
                end
                3'b010: begin //W - store word
                    mem[mem_index] <= WriteDataM;
                end
                default: mem[mem_index] <= WriteDataM; //Default to word
            endcase
        end
    end

    //Read logic: hanndles byte, halfword, and word reads with sign extension
    always_comb begin
        case(funct3M)
            3'b000: begin //LB - load byte (sign-extended)
                case(byte_offset)
                    2'b00: ReadDataM = {{24{mem[mem_index][7]}},  mem[mem_index][7:0]};
                    2'b01: ReadDataM = {{24{mem[mem_index][15]}}, mem[mem_index][15:8]};
                    2'b10: ReadDataM = {{24{mem[mem_index][23]}}, mem[mem_index][23:16]};
                    2'b11: ReadDataM = {{24{mem[mem_index][31]}}, mem[mem_index][31:24]};
                endcase
            end
            3'b001: begin //LH - load halfword (sign-extended)
                case(byte_offset[1])
                    1'b0: ReadDataM = {{16{mem[mem_index][15]}}, mem[mem_index][15:0]};
                    1'b1: ReadDataM = {{16{mem[mem_index][31]}}, mem[mem_index][31:16]};
                endcase
            end
            3'b010: begin //LW - load word
                ReadDataM = mem[mem_index];
            end
            3'b100: begin //LBU - load byte unsigned (zero-extended)
                case(byte_offset)
                    2'b00: ReadDataM = {24'b0, mem[mem_index][7:0]};
                    2'b01: ReadDataM = {24'b0, mem[mem_index][15:8]};
                    2'b10: ReadDataM = {24'b0, mem[mem_index][23:16]};
                    2'b11: ReadDataM = {24'b0, mem[mem_index][31:24]};
                endcase
            end
            3'b101: begin //LHU - load halfword unsigned (zero-extended)
                case(byte_offset[1])
                    1'b0: ReadDataM = {16'b0, mem[mem_index][15:0]};
                    1'b1: ReadDataM = {16'b0, mem[mem_index][31:16]};
                endcase
            end
            default: ReadDataM = mem[mem_index]; // Default to word
        endcase
    end
endmodule