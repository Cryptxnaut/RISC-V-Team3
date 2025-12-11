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

    //request registers
    logic [ADDRESS_WIDTH-1:0] req_addr;
    logic [DATA_WIDTH-1:0] req_wdata;
    logic [3:0] req_byte_en;
    logic req_we;
    logic req_re;
    logic hit_status; //registered hit/miss status for current request


    //address breakdown
    /* verilator lint_off UNUSED */
    logic [OFFSET_BITS-1:0] offset; //reserved for future multi-word line support
    /* verilator lint_on UNUSED */
    logic [INDEX_BITS-1:0] index;
    logic [TAG_BITS-1:0] tag;

    assign offset = req_addr[OFFSET_BITS-1:0]; //[1:0] for 4 byte line
    assign index = req_addr[OFFSET_BITS + INDEX_BITS -1: OFFSET_BITS]; //[10:2]
    assign tag = req_addr[ADDRESS_WIDTH-1: OFFSET_BITS + INDEX_BITS]; //[31:11]

    //cache storage
    logic cache_valid [0:NUM_SETS-1][0:ASSOC-1];    //[512][2] 
    logic [TAG_BITS-1:0] cache_tag [0:NUM_SETS-1][0:ASSOC-1];
    logic [DATA_WIDTH-1:0] cache_data [0:NUM_SETS-1][0:ASSOC-1];
    logic cache_dirty [0:NUM_SETS-1][0:ASSOC-1];

    //0 = way0, 1 = way1
    logic lru_bit [0:NUM_SETS-1]; //1 bit per set for 2-way
    logic hit_any;

    //Hit detection 
    logic [ASSOC-1:0] hit_way;
    always_comb begin
        for(int i = 0; i < ASSOC; i++)begin
            //check if slot is valid and tags match, way0 1
            hit_way[i] = cache_valid[index][i] && (cache_tag[index][i] == tag);
        end
        hit_any = |hit_way; //or all the wayhit signals, rets 1 if any way hit
    end
    //check which way was hit
    logic hit_way_id; //eiher 0 or 1
    always_comb begin 
        hit_way_id = 0;
        if(hit_way[1]) hit_way_id = 1;
    end
    assign cpu_hit = hit_status; //registered hit signal to CPU 

    //victim selection
    logic victim_way; //0 or 1
    always_comb begin
        //choose invalid way, if both valid use lru
        if(!cache_valid[index][0]) begin
            victim_way = 0; //use way0 if invalid so valid data not overwritten
        end
        else if(!cache_valid[index][1]) begin
            victim_way = 1; //else use way1 if invalid
        end
        else begin
            victim_way = lru_bit[index]; 
        end
    end

    //save victm info registers
    logic saved_victim_way; //which way is victim being evicted
    logic [TAG_BITS-1:0] saved_victim_tag; //tag of victim being evicted
    logic [DATA_WIDTH-1:0] saved_victim_data;  //data of victim being evicted for writeback

    //FSM states
    typedef enum logic [2:0]{
        S_IDLE,         //waiting for request
        S_CHECK,        //checks cache for hit or miss
        S_HIT,          //cache hit
        S_MISS,         //cache miss
        S_WRITEBACK,    //write back dirty line to mem
        S_ALLOCATE,     //gets new line from mem
        S_RESPOND       //respond to CPU
    } my_state;

    my_state current_state;

    //output and datapath logic
    //mem request which depend on state
    assign mem_req = (current_state == S_WRITEBACK) || (current_state == S_ALLOCATE);
    assign mem_we = (current_state == S_WRITEBACK);

    always_comb begin
        if(current_state == S_WRITEBACK) 
            mem_addr = {saved_victim_tag, index, {OFFSET_BITS{1'b0}}};
        else
            mem_addr = {tag, index, {OFFSET_BITS{1'b0}}};
    end

    assign mem_wdata = saved_victim_data;
    assign mem_byte_en = 4'b1111; //always write full word to mem

    always_comb begin
        cpu_ready = (current_state == S_RESPOND);
    end

    //update datapath on clk
    // always_ff @(posedge clk) begin
    //     case(current_state)
    //         S_HIT: begin
    //             //read hit
    //             cpu_rdata <= cache_data[index][hit_way_id];

    //             //write hit
    //             if(cpu_we) begin
    //                 for(int i = 0; i < 4; i++)
    //                     if(cpu_byte_en[i])
    //                         cache_data[index][hit_way_id][i*8 +: 8] <= cpu_wdata[i*8 +: 8];
    //                 cache_dirty[index][hit_way_id] <= 1'b1;
    //             end

    //             //update lru 
    //             if(hit_way_id == 0)
    //                 lru_bit[index] <= 1;
    //             else
    //                 lru_bit[index] <= 0;
    //         end

    //         S_WRITEBACK: begin
    //             if(mem_ready) cache_dirty[index][victim_way] <= 1'b0;
    //         end

    //         S_ALLOCATE: begin
    //             if(mem_ready) begin
    //                 cache_data[index][victim_way] <= mem_rdata;
    //                 cache_tag[index][victim_way] <= tag;
    //                 cache_valid[index][victim_way] <= 1'b1;#

    //                 //full word
    //                 cache_data[index][victim_way] <= mem_rdata;

    //                 //store after allocate
    //                 if(cpu_we) begin
    //                     for(int i = 0; i < 4; i++)
    //                         if(cpu_byte_en[i])
    //                             cache_data[index][victim_way][i*8 +: 8] <= cpu_wdata[i*8 +: 8];
    //                 end

    //                 //update lru
    //                 if(victim_way == 0)
    //                     lru_bit[index] <= 1;
    //                 else
    //                     lru_bit[index] <= 0;
    //             end
    //         end


    //         S_RESPOND: begin
    //             if(hit_any)
    //                 cpu_rdata <= cache_data[index][hit_way_id];
    //             else
    //                 cpu_rdata <= cache_data[index][victim_way];
    //         end
    //     endcase
    // end

    //separate initial block for array initialization (Verilator-friendly)
    integer i, j;
    initial begin
        for(i = 0; i < NUM_SETS; i = i + 1) begin
            lru_bit[i] = 1'b0;
            for(j = 0; j < ASSOC; j = j + 1) begin
                cache_valid[i][j] = 1'b0;
                cache_dirty[i][j] = 1'b0;
                cache_tag[i][j] = '0;
                cache_data[i][j] = '0;
            end
        end
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            //initialise state and control signals
            current_state <= S_IDLE;

            //clear request reg
            req_addr <= '0;
            req_wdata <= '0;
            req_byte_en <= '0;
            req_we <= 1'b0;
            req_re <= 1'b0;
            hit_status <= 1'b0;

            //clear victim save regs
            saved_victim_way <= 1'b0;
            saved_victim_tag <= '0;
            saved_victim_data <= '0;

            cpu_rdata <= '0; //clear output
            
            //reset all cache lines on reset
            for(int i = 0; i < NUM_SETS; i++) begin
                for(int j = 0; j < ASSOC; j++) begin
                    cache_valid[i][j] = 1'b0;
                end
            end

        end
        else begin
            case(current_state)
                S_IDLE: begin
                    if(cpu_valid) begin // save all req sigs as they may change
                        //latch request
                        req_addr <= cpu_addr;
                        req_wdata <= cpu_wdata;
                        req_byte_en <= cpu_byte_en;
                        req_we <= cpu_we;
                        req_re <= cpu_re;
                        current_state <= S_CHECK;
                    end
                end

                S_CHECK: begin
                    hit_status <= hit_any; //latch hit/miss status
                    if(hit_any) 
                        current_state <= S_HIT;
                    else 
                        current_state <= S_MISS;
                end

                S_HIT: begin
                //read hit
                if(req_re) begin
                    cpu_rdata <= cache_data[index][hit_way_id];
                end

                //write hit
                if(req_we) begin
                    for(int byte_i = 0; byte_i < 4; byte_i++)
                        if(req_byte_en[byte_i])
                            cache_data[index][hit_way_id][byte_i*8 +: 8] <= req_wdata[byte_i*8 +: 8];
                    cache_dirty[index][hit_way_id] <= 1'b1;
                end

                //update lru 
                if(hit_way_id == 0)
                    lru_bit[index] <= 1;
                else
                    lru_bit[index] <= 0;
                    
                current_state <= S_RESPOND;
                end

                S_MISS: begin
                    //save victim info
                    saved_victim_way <= victim_way;
                    saved_victim_tag <= cache_tag[index][victim_way];
                    saved_victim_data <= cache_data[index][victim_way];
                    
                    if(cache_dirty[index][victim_way])
                        current_state <= S_WRITEBACK;
                    else
                        current_state <= S_ALLOCATE;
                end

                S_WRITEBACK: begin
                    if(mem_ready) begin
                        cache_dirty[index][saved_victim_way] <= 1'b0;
                        current_state <= S_ALLOCATE;
                    end
                end

                S_ALLOCATE: begin
                    if(mem_ready) begin
                        //mem has sent data - install new line in cache
                        logic [DATA_WIDTH-1:0] merged_data;
                        
                        // Merge memory data with byte-masked write
                        merged_data = mem_rdata;
                        if(req_we) begin
                            for(int byte_i = 0; byte_i < 4; byte_i++) begin
                                if(req_byte_en[byte_i])
                                    merged_data[byte_i*8 +: 8] = req_wdata[byte_i*8 +: 8];
                            end
                        end

                        //new line in cache victim way with merged data
                        cache_data[index][victim_way] <= merged_data;
                        cache_tag[index][victim_way] <= tag;
                        cache_valid[index][victim_way] <= 1'b1;
                        cache_dirty[index][victim_way] <= req_we; //dirty if store, clean if load

                        //for load after miss, set cpu_rdata from memory
                        if(req_re) begin
                            cpu_rdata <= mem_rdata;
                        end

                        //update lru as new filled way is now most recently used
                        if(victim_way == 0)
                            lru_bit[index] <= 1; //way0 used evict way0 next
                        else
                            lru_bit[index] <= 0; //way1 used evict way1 next
                            
                        current_state <= S_RESPOND;
                    end
                end

                S_RESPOND: begin
                    current_state <= S_IDLE;
                end

                default: current_state <= S_IDLE;
            endcase
        end
    end

endmodule


// git rev-parse --abbrev-ref HEAD
// git status --porcelain
// git log --oneline -n5 --decorate
// git push origin Cache
// git fetch origin
// git log --oneline origin/Cache -n5
// git log --oneline origin/Pipeline -n5
// git log --oneline origin/main -n5

