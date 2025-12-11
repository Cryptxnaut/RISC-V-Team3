module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter MEMORY_SIZE = 131072,         // 128 KB
    parameter BASE_ADDRESS = 32'h0000_0000, // DATA MEMORY STARTS AT 0x00000000
    parameter INIT_FILE  = "data.hex"
)(
    input  logic clk,
    input  logic MemWriteM,
    input  logic [2:0] MemOpM,              // funct3 from instruction
    input  logic [ADDRESS_WIDTH-1:0] ALUResultM,
    input  logic [DATA_WIDTH-1:0] WriteDataM,
    output logic [DATA_WIDTH-1:0] ReadDataM
);

    logic [7:0] mem [0:MEMORY_SIZE-1];
    localparam MEM_ADDR_WIDTH = $clog2(MEMORY_SIZE);

    wire [ADDRESS_WIDTH-1:0] offset = ALUResultM - BASE_ADDRESS;
    wire [MEM_ADDR_WIDTH-1:0] addr = offset[MEM_ADDR_WIDTH-1:0];

    // initialize memory
    initial begin
        if (INIT_FILE != "") begin
            $display("Loading data memory from: %s", INIT_FILE);
            $readmemh(INIT_FILE, mem);
        end
    end

    logic [31:0] loaded_word;

    always_comb begin
        loaded_word = {
            mem[addr+3],
            mem[addr+2],
            mem[addr+1],
            mem[addr]
        };

        case (MemOpM)
            3'b000: ReadDataM = {{24{loaded_word[7]}},  loaded_word[7:0]};     // LB
            3'b001: ReadDataM = {{16{loaded_word[15]}}, loaded_word[15:0]};    // LH
            3'b010: ReadDataM = loaded_word;                                    // LW
            3'b100: ReadDataM = {24'b0, loaded_word[7:0]};                      // LBU
            3'b101: ReadDataM = {16'b0, loaded_word[15:0]};                     // LHU
            default: ReadDataM = 32'b0;
        endcase
    end

    always_ff @(posedge clk) begin
        if (MemWriteM) begin
            case (MemOpM)
                3'b000: mem[addr] <= WriteDataM[7:0];                   // SB
                3'b001: begin                                          // SH
                    mem[addr]   <= WriteDataM[7:0];
                    mem[addr+1] <= WriteDataM[15:8];
                end
                3'b010: begin                                          // SW
                    mem[addr]   <= WriteDataM[7:0];
                    mem[addr+1] <= WriteDataM[15:8];
                    mem[addr+2] <= WriteDataM[23:16];
                    mem[addr+3] <= WriteDataM[31:24];
                end
            endcase
        end
    end
endmodule
