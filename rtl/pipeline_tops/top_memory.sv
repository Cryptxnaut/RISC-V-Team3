module top_memory #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter MEMORY_SIZE = 1024,
    parameter BASE_ADDRESS = 32'h0000_0000,
    parameter WRITE_WIDTH = 5
) (
    input logic clk,
    input logic rst,
    input logic StallM, // stall signal for M/W stages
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
    output logic RegWriteM_hu,  //fixed name

    output logic MemReadyM, //to hazard unit for stall
    output logic CacheHitM //for performance testing of design
);

    logic [DATA_WIDTH-1:0] ReadDataM;
    logic MemEnableM;
    
    // Debug memory stage
    integer m_cycle = 0;
    always @(posedge clk) begin
        if(m_cycle < 50 && (MemWriteM || ResultSrcM[0])) begin
            $display("[CYC%02d M] Rd=x%d addr=0x%h ready=%b stall=%b", 
                     m_cycle, RdM, ALUResultM_M, MemReadyM, StallM);
        end
        m_cycle <= m_cycle + 1;
    end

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

    // Align write data and byte enables for byte/halfword stores
    logic [DATA_WIDTH-1:0] WriteDataM_aligned;
    logic [3:0] ByteEnM_shifted;
    logic [1:0] write_offset;
    assign write_offset = ALUResultM_M[1:0];
    
    always_comb begin
        // Shift write data to correct byte lane
        case(write_offset)
            2'b00: WriteDataM_aligned = WriteDataM;
            2'b01: WriteDataM_aligned = {16'h0, WriteDataM[7:0], 8'h0};
            2'b10: WriteDataM_aligned = {8'h0, WriteDataM[7:0], 16'h0};
            2'b11: WriteDataM_aligned = {WriteDataM[7:0], 24'h0};
        endcase
        
        // Shift byte enables to match address offset
        case(write_offset)
            2'b00: ByteEnM_shifted = ByteEnM;
            2'b01: ByteEnM_shifted = ByteEnM << 1;
            2'b10: ByteEnM_shifted = ByteEnM << 2;
            2'b11: ByteEnM_shifted = ByteEnM << 3;
        endcase
    end

    data_cache #(
        .CACHE_BYTES(4096), // 4KB cache
        .LINE_BYTES(4),     // 4 bytes
        .ASSOC(2),          // 2-way set associative
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) data_cache_inst (
        .clk(clk),
        .rst(rst),

        .cpu_valid(MemEnableM),

        .cpu_addr(ALUResultM_M),
        .cpu_wdata(WriteDataM_aligned),
        .cpu_byte_en(ByteEnM_shifted), 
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

    //byte extraction logic for loads
    //ByteEnM encoding: 0001=byte, 0011=halfword, 1111=word
    //address bits [1:0] determine which byte/halfword
    logic [DATA_WIDTH-1:0] ReadDataM_extracted;
    logic [1:0] byte_offset;
    assign byte_offset = ALUResultM_M[1:0];
    
    always_comb begin
        case(ByteEnM)
            4'b0001: begin // LB/LBU - byte
                case(byte_offset)
                    2'b00: ReadDataM_extracted = {{24{1'b0}}, ReadDataM[7:0]};
                    2'b01: ReadDataM_extracted = {{24{1'b0}}, ReadDataM[15:8]};
                    2'b10: ReadDataM_extracted = {{24{1'b0}}, ReadDataM[23:16]};
                    2'b11: ReadDataM_extracted = {{24{1'b0}}, ReadDataM[31:24]};
                endcase
            end
            4'b0011: begin // LH/LHU - halfword
                case(byte_offset[1])
                    1'b0: ReadDataM_extracted = {{16{1'b0}}, ReadDataM[15:0]};
                    1'b1: ReadDataM_extracted = {{16{1'b0}}, ReadDataM[31:16]};
                endcase
            end
            default: ReadDataM_extracted = ReadDataM; //LW - full word
        endcase
    end


    M_W #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .WRITE_WIDTH(WRITE_WIDTH)
    ) M_W_inst (
        .clk(clk),
        .rst(rst),
        .en(~StallM), //advance only when not stalled
        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .ALUResultM(ALUResultM_M),
        .ReadDataM(ReadDataM_extracted),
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
