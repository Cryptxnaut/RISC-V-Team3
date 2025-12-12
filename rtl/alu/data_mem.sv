module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 131072,  //128KB to accommodate large datasets
    parameter BASE_ADDRESS = 32'h0001_0000,
    parameter INIT_FILE  = "data.hex"
)(
    input logic clk,
    input logic MemWriteM,
    input logic [2:0] funct3M, //determines byte/half/word access
    input logic [ADDRESS_WIDTH-1:0] ALUResultM,
    input logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [DATA_WIDTH-1:0] ReadDataM
);
    // Memory: byte-addressed array
    logic [7:0] mem [0:MEMORY_SIZE-1];

    // Local var number of bits to index mem byte entries
    localparam MEM_ADDR_WIDTH = $clog2(MEMORY_SIZE); 

    // Calculate byte address relative to base
    logic [MEM_ADDR_WIDTH-1:0] addr;
    assign addr = ALUResultM[MEM_ADDR_WIDTH-1:0] - BASE_ADDRESS[MEM_ADDR_WIDTH-1:0];

    // Load the init file if provided
    initial begin
        if (INIT_FILE != "") begin
            $display("Loading %s into data memory at base 0x%h", INIT_FILE, BASE_ADDRESS);
            $readmemh(INIT_FILE, mem);
        end
    end

    // LOAD LOGIC - Read from byte-addressed memory based on funct3
    always_comb begin
        case(funct3M)
            3'b000: begin // LB - load byte (sign-extended)
                ReadDataM = {{24{mem[addr][7]}}, mem[addr]};
            end
            3'b001: begin // LH - load halfword (sign-extended)
                ReadDataM = {{16{mem[addr+1][7]}}, mem[addr+1], mem[addr]};
            end
            3'b010: begin // LW - load word
                ReadDataM = {mem[addr+3], mem[addr+2], mem[addr+1], mem[addr]};
            end
            3'b100: begin // LBU - load byte unsigned (zero-extended)
                ReadDataM = {24'b0, mem[addr]};
            end
            3'b101: begin // LHU - load halfword unsigned (zero-extended)
                ReadDataM = {16'b0, mem[addr+1], mem[addr]};
            end
            default: begin // Default to word
                ReadDataM = {mem[addr+3], mem[addr+2], mem[addr+1], mem[addr]};
            end
        endcase
    end

    // STORE LOGIC - Write to byte-addressed memory based on funct3
    always_ff @(posedge clk) begin
        if(MemWriteM) begin
            case(funct3M)
                3'b000: begin // SB - store byte
                    mem[addr] <= WriteDataM[7:0];
                end
                3'b001: begin // SH - store halfword
                    mem[addr]   <= WriteDataM[7:0];
                    mem[addr+1] <= WriteDataM[15:8];
                end
                3'b010: begin // SW - store word
                    mem[addr]   <= WriteDataM[7:0];
                    mem[addr+1] <= WriteDataM[15:8];
                    mem[addr+2] <= WriteDataM[23:16];
                    mem[addr+3] <= WriteDataM[31:24];
                end
                default: begin // Default to word
                    mem[addr]   <= WriteDataM[7:0];
                    mem[addr+1] <= WriteDataM[15:8];
                    mem[addr+2] <= WriteDataM[23:16];
                    mem[addr+3] <= WriteDataM[31:24];
                end
            endcase
        end
    end
endmodule
