# Personal Statement - Jai - Contributions to RISC-V RV32I CPU Project

## Overview
During the project, I was responsible for the ALU subsystem in the single cycle design, the pipeline debugging and hazard handling logic in the Pipeline branch, implementing the complete memory hierarchy (Data cache logic) for a 2way set associative cache in the Cache branch and the branch prediction logic for the BranchPrediction branch. My work also involved extensive debugging of hazard timings, cache coherency issues and this project provided me with the oppertunity to gain a deeper understanding of computer architecture principles like pipelining hazards, cache design and branch prediction.

## Single Cycle CPU - origin/main


For the single-cycle CPU, I was developing the ALU subsection, including the Register file, Data Memory and related MUX blocks.
<img width="806" height="241" alt="image" src="https://github.com/user-attachments/assets/b79101b1-0fa1-4c7b-a85c-a391e05a9b44" />

**Commits (origin/main):**
- [`ba148ac`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/ba148ac) - Completed alu.sv with operations
- [`57a8db9`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/57a8db9) - Implemented alusrc.sv multiplexer for immediate values
- [`e1d619f`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/e1d619f) - Completed alu_top.sv integration
- [`0143f1a`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/0143f1a) - Created result_mux for write-back selection

The designs created were based on the logic and design in the Digital Design and Computer Architecture RISC-V eddition by Harris and Harris, chapter 7.

---
## Pipelined CPU - 5-Stage Implementation - Pipeline branch
<img width="1269" height="876" alt="image" src="https://github.com/user-attachments/assets/3e66c1e2-56f0-4db3-aeee-c54382d2ebe2" />

For the Pipeline branch development, I was working on the Execute-Memory and Memory-Writeback registers while Xabat worked on Fetch-Decode and Decode-Execute. I also developed the hazard unit based on the logic in page 453 of the Computer Architecture RISC-V edition book. I then worked with the rest of the team to connect the hazard unit to various modules on the CPU design.

**Commits (origin/Pipeline):**
- [`216028f`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/216028f) - Wrote pipeline registers M_W and E_M
- [`c89b7e5`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/c89b7e5) - updated pipes and result_mux logic
- [`03051db`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/03051db) - Created initial Hazard logic
- [`3ff0337`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/3ff0337) - Created top_execute
- [`e0ef4e8`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/e0ef4e8) - Updates to hazard.sv and created FwdA_mux and FwdB_mux which contain the data forwarding logic

### Debugging for verify.cpp
- [`37addca`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/37addca) - Implemented byte-level memory access with funct3
- [`3b7c71e`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/3b7c71e) - Test 4 working, modified memory size to 131072
- [`af2a88f`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/af2a88f) - Test 5 passed, changed datamem from word to byte addressing
- [`0a4411d`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/0a4411d) - Added logic for ALUOp1Src (AUIPC/LUI support)

verify.cpp test initially failed due to numerous issues:

- The initial implementation was using word addressing for the data memory, which is not suitable for test 5. I modified this to byte addressing with proper indexing ALUResultM[16:2] and enabled the correct memory access for LB, LH and LW instructions
- Another issue was that LBU was reading from the wrong byte offset, so I implemented the proper byte extraction using funct3
- The original ALU could only do RS1 + Imm, but LUI requires different operand sources. To solve this, I implemented an ALUOp1Src 2bit mux in the Execute stage.
---

## Cache Implementation - 2-way Set-Associative Design - Cache Branch

I developed a 2-way set-associative cache with 16 total cache lines with 4 words per line. The Least Recently Used (LRU) policy was used for the replacement logic, and a write back was implemented with dirty bit tracking. This design was heavily inspired by Chapter 2 of Computer Architecture: A Quantitative Approach.

Cache organisation
```
Number of Sets:    512 sets
Associativity:     2 ways
Block Size:        4 bytes (1 word)
Replacement:       LRU (Least Recently Used)
Write Policy:      Write-back with dirty bits
Tag Bits:          21 bits
Index Bits:        9 bits  
Offset Bits:       2 bits
```
**Commits (Cache branch):**
- [`f668bb3`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/f668bb3) - Added cache directory with data_cache.sv module
- [`a7d9cf5`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a7d9cf5) - Initial data_cache implementation
- [`b9fc797`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/b9fc797) - Updated data_cache with error fixes
- [`3bf1e08`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/3bf1e08) - Updated data_cache and top_mem integration
- [`8ae291b`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/8ae291b) - Fixed FSM state transitions, removed errors
- [`a4a1f96`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a4a1f96) - Added ByteEnM, MemReadyM, CacheHit debug signals
- [`68b00c3`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/68b00c3) - Cache integration in all pipeline tops
- [`a0f3d02`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a0f3d02) - Fixed bugs in top_mem and hazard.sv cacheStall logic
- [`0071fa8`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/0071fa8) - Cache testbench working


**FSM States:**
1. **IDLE** - Waiting for memory request
2. **CHECK** - Tag comparison for both ways
3. **HIT** - Data read/write on cache hit
4. **MISS** - Cache miss detected
5. **WRITEBACK** - Write dirty block to main memory
6. **ALLOCATE** - Fetch new block from main memory
7. **RESPOND** - Present data to CPU

Critical cache-pipeline integration issues
After integrating the cache, the tests were continuously failing. The cache would only perform 2 memory accesses instead of the expected number. During debugging, I found that there was some instruction loss during the cache stalls.

The hazard units FlushE logic was wrong:
```systemverilog
assign FlushE = lwStall | PCSrcE;
```
During a cache stall, the cache is busy, so cacheStall = 1, and when a load instruction is detected, lwStall = 1. So the Pipeline flushed the execute stag,e causing the instruction to be lost

The fix:
```systemverilog
//prevent flushing execute stage when cache is stalled
assign FlushE = (lwStall & ~cacheStall) | (PCSrcE & ~cacheStall);
```
This works because the load hazards still create bubbles unless the cache is stalling, and Branch/jump flushes still occur unlessthe  cache is stalling, so the cache operations can complete without losing the instruction. Once the cache completes, the normal hazard handling continues.

This fix brought my verify.cpp pass rate from 0/5 to 4/5, and showed me the importance of memory hierarchy timing

### Cache integration

- [`68b00c3`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/68b00c3) - Cache integration in all pipeline tops
- [`a0f3d02`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a0f3d02) - Fixed StallF and StallD logic

The CPU now handles 3 types of hazards
- Data Hazards - Forwarding logic
```systemverilog
// ForwardAE: Choose source for ALU operand A
always_comb begin
    if (((Rs1E == RdM) && RegWriteM && !ResultSrcM_isLoad) && (Rs1E != 0))
        ForwardAE = 2'b10;  // Forward from Memory stage (ALU result)
    else if (((Rs1E == RdW) && RegWriteW) && (Rs1E != 0))
        ForwardAE = 2'b01;  // Forward from Writeback stage
    else
        ForwardAE = 2'b00;  // No forwarding, use register file value
end
```
- Load use Hazard - Pipeline stalls
```systemverilog
logic lwStall;
assign lwStall = ResultSrcE_isLoad && ((RdE == Rs1D) || (RdE == Rs2D));
```
Given a scenario like this 
``` assembly
lw   x1, 0(x2)  #Execute stage: loading data from memory
add  x3, x1, x4   #Decode stage: needs x1, but not ready yet
```
This solves this situation by stalling the  fetch and decode stage for 1 cycle, allowing the load to reach Writeback before the add proceeds. A bubble is inserted in Execute by flushing it.

- Cache stalls
```systemverilog
logic cacheStall;
assign cacheStall = MemEnableM & ~MemReadyM;

//stall all stages during cache operations
assign StallF = lwStall | cacheStall;  //freeze PC, don't fetch new instructions
assign StallD = lwStall | cacheStall;  //hold instruction in decode
assign StallE = cacheStall;            //freeze execute stage
assign StallM = cacheStall;            //wait for cache to complete
```
It is important to stall all the stages as if we don't, when the cache complete,s the pipeline won't be synchronised as earlier instructions may be ahead of where they should be.

The final solution is that both conditions for FlushE must be aware of any cacheStalls

```systemverilog
assign FlushD = PCSrcE;  
assign FlushE = (lwStall & ~cacheStall) | (PCSrcE & ~cacheStall);
```

ByteEn for Subword access
**Commits (Cache branch):**
- [`a4a1f96`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a4a1f96) - Added ByteEnM to top_memory
- [`828fff7`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/828fff7) - Fixed LBU/SB byte alignment in top_mem

The problem was that the control unit was not producing ByteEn signals for byte/halfword stores, So i extracted the byte enable from funct3
```systemverilog
always_comb begin
    case(InstrD[14:12])  //funct3
        3'b000: ByteEnD = 4'b0001;  //SB - store byte
        3'b001: ByteEnD = 4'b0011;  //SH - store halfword  
        3'b010: ByteEnD = 4'b1111;  //SW - store word
        3'b100: ByteEnD = 4'b0001;  //LBU - load byte unsigned
        3'b101: ByteEnD = 4'b0011;  //LHU - load halfword unsigned
        default: ByteEnD = 4'b1111;
    endcase
end
```
With the 2-way cache implementation, typical cache hit rates exceeded 90% for the test programs, significantly reducing average memory access time compared to direct main memory access

## Achieving 5/5 tests for verify.cpp

- [`da709f7`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/da709f7) - Program loading path error fix
- [`091fd71`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/091fd71) - Added data_mem file initialization, modified base address
- [`a02972e`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a02972e) - Modified cu_pipeline for immediate ALUSrc, fixed reg_file, included NOP in F_D
- [`85071e4`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/85071e4) - More tests for test 3 and 5

These changes achieved 4/5, but i was still having an issue with the TestJalRet as it was returning 51 instead of 53. 

- [`4f33d53`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/4f33d53) - 4/5 tests passing - TestPdf works (15363), TestJalRet fails (51)
- [`f408298`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/f408298) - 4/5 passing, documented TestJalRet issues
- [`cc271cb`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/cc271cb) - 5/5 working!
- [`b82ed5e`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/b82ed5e) - 5/5 tests passing with real gaussian data format, Fixed BASE_ADDRESS to 0x10000

The problem was with the timing of the three consecutive JAL instructions. 
``` assembly
jal ra, add_one  # Call 1: a0 = 50 → 51, ra = return_addr1
jal ra, add_one  # Call 2: a0 = 51 → 52, ra = return_addr2  
jal ra, add_one  # Call 3: a0 = 52 → 53, ra = return_addr3
ret              # Return using ra
```
My original Flush logic:
```systemverilog
assign FlushE = (lwStall & ~cacheStall) | (PCSrcE & ~JumpE);
```
This was the problem, as the second JAL overlaps in the pipeline before the first JAL completes.

<img width="940" height="235" alt="image" src="https://github.com/user-attachments/assets/60fdda23-972a-4349-aa26-fd2a412a9aa3" />

I also realised that 5_pdf was also not working as the register writes on the negative edge, while the pipeline register F_D flushes on the positive edge. So I needed to create a solution with cache protection.

```systemverilog
assign FlushE = (lwStall & ~cacheStall) | (PCSrcE & ~cacheStall);
```

This was the most valuable debugging experience I got from this project, as it taught me that the timing in pipelined systems is not just about the clock cycles, but about the clock edges, propagation delays and the interactions between sync and async signals

Base address bug:
- [`b82ed5e`](https://github.com/Cryptxnaut/RISC-V-Team3/commit/b82ed5e) - Fixed BASE_ADDRESS to 0x10000

After modifying the flush logic, TestPDF was returning 200 instead of 15363.
So I checked the BNE instruction logic, the gaussian data and the data memory access where i founf that the Base address was wrong.

```systemverilog
parameter BASE_ADDRESS = 32'h0000000  //wrong
parameter BASE_ADDRESS = 32'h00010000  //correct
```
After this, the cache branch was working with 5/5 passed.
This taught me to always verify the memory map assumptions

--- 

I also found my teammate Vincent, on a Mac, couldn't compile the design that worked for me on my WSL system

I realised that the Mac Verilator 5.038 was stricter with warnings in the System Verilog and would not compile, so we worked together to add explicit declarations and fix invalid port connections.

---

## Branch Prediction - BranchPrediction Branch

To reduce the control hazard penalties, I implemented a 2-bit counter branch predictor based on the design in Computer Architecture: A Quantitative Approach, Appendix C

<img width="904" height="570" alt="image" src="https://github.com/user-attachments/assets/0906c199-31b8-422c-aae7-f52d91b36789" />


```system verilog
module branch_predictor #(
    parameter BUFFER_SIZE = 256,  //number of entries in the prediction buffer
    parameter INDEX_BITS = 8    //log2(BUFFER_SIZE)
)(
    input  logic clk,
    input  logic rst,
    
    //Fetch stage - make prediction
    input  logic [31:0] PC_F,       //current PC in fetch stage
    output logic predict_taken_F,    //prediction so 1=taken, 0=not taken
    
    // Execute stage - update prediction
    input  logic        is_branch_E,        //is this instruction a branch?
    input  logic [31:0] PC_E,         //PC of branch in execute stage
    input  logic        branch_taken_E,     //actual branch outcome
    input  logic        branch_resolved_E   //branch has been resolved (update predictor)
);

    // 2-bit counter states
    // 00 - Strongly Not Taken
    // 01 - Weakly Not Taken
    // 10 - Weakly Taken
    // 11 - Strongly Taken
    // Prediction is taken if counter >= 2 so(bit[1] == 1)

    //check Computer Architecture a quantitative approach3.3
    logic [1:0] prediction_table [0:BUFFER_SIZE-1];
    
    //index calculation use lower bits of PC
    //not bottom 2  as for assignment
    logic [INDEX_BITS-1:0] fetch_index;
    logic [INDEX_BITS-1:0] execute_index;
    
    assign fetch_index = PC_F[INDEX_BITS+1:2];
    assign execute_index = PC_E[INDEX_BITS+1:2];
    
    //make prediction based on MSB of 2bit counter
    assign predict_taken_F = prediction_table[fetch_index][1];
    
    //initialise prediction table to weakly not taken (01)
    integer i;
    always_ff @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < BUFFER_SIZE; i = i + 1) begin
                prediction_table[i] = 2'b01; //use blocking assignment in reset
            end
        end 
        else if (branch_resolved_E && is_branch_E) begin
            //update prediction based on actual outcome
            case (prediction_table[execute_index])
                2'b00: begin  //strongly Not Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b01;  //move to Weakly Not Taken
                    //else stay in Strongly Not Taken
                end
                
                2'b01: begin  //weakly Not Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b10;  //move to Weakly Taken
                    else
                        prediction_table[execute_index] <= 2'b00; //move to Strongly Not Taken
                end
                
                2'b10: begin //weakly Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b11; //move to Strongly Taken
                    else
                        prediction_table[execute_index] <= 2'b01; //move to Weakly Not Taken
                end
                
                2'b11: begin // Strongly Taken
                    if (!branch_taken_E)
                        prediction_table[execute_index] <= 2'b10; //move to Weakly Taken
                    //else stay in Strongly Taken
                end
            endcase
        end
    end
    
endmodule
```

Without this prediction, every branch causes a 2-3 cycle penalty.

The benefit of 2 bits over just 1 is that if there is a misprediction once:
- Starts in Strongly taken 11
- Loop exits MISS so moves to weakly taken 10
- loop reenters predicts taken - HIT - moves back to strongly taken

The predictor is integrated and trained, achieving around 85-90% accuracy on loop-heavy code, but not yet steering fetch (no Branch Target Buffer implemented). The predictor learns branch patterns even though we still flush all control flow to maintain correctness. Future work would add a BTB to enable speculative fetch.

---

## Reflection - what I learned

### Technical skills

- Hardware Timing Analysis:
  I learned to be more careful of clock edge sensitivity and to consider propagation delays in the pipelined implementations

- Debugging
  I learned to add debugging outputs strategically e.g for BNE counters or register writes. I also relied on GTKWave for waveform analysis to check for issues in timing
- Cache Design
  I learned about LRU implementation with dirty bits and learned about the FSM required for the logic from various textbooks,s especially Computer Architecture: A quantitative approach
- Git
  Being the Repo master, this project also taught me a lot about working in a team using GitHub, where initially we had many issues with merge conflicts and errors, but I learned to and encouraged the rest of the team to use branch-based development and learned to add more meaningful commit messages with more technical information

### Mistakes and Solutions

- Premature optimisation
  Earlier in the project, I tried to develop a branch predictor before fully understanding the issues in the pipeline branch, thinking it would solve my timing issues.
  I learned that it was more important to pause and understand the errors of why test wern't running before implementing potential solutions, which, if not careful, can cause more errors

- Inadequate Documentation
  My early commits did not contain much useful information about what was being implemented or fixed, making it harder when I was debugging the verify.cpp file.

- Platform assumptions
  Incorrectly assuming because of the verify.cpp files ran on my WSL, it would also run on other platforms. So, I know to always check that there are minimal warnings, as some stricter verilator versions won't run

### If I could do it again

- Start with formal verification
  I would use GTKWave earlier and not jump to conclusions, which would have allowed me to find the FlushE/cacheStall bug, which took many hours to debug
- Add performance counters
  Add hardware counters for branch mispredictions, cache misses, stall cycles, etc., as it would allow me to check the performance, as well as if the logic is correct
  
### If given more time, I would implement:

Branch Target Buffer (BTB)
- Currently, the predictor trains but doesn't steer fetch, but with BTB, the CPU can enable a speculative fetch from the predicted target address, keeping the pipeline busy.

Multi-word Cache Lines
   - Currently, there is only 1 word per line but having 4 words per line (16 bytes) can exploit spatial locality in array accesses, but a trade off is that it would increase the miss penalty
     
Write Buffer
   - Currently, the pipeline stalls during the WRITEBACK state, creating a 4-entry write buffer for dirty evictionscan hide writeback latency and reduce stalls
     
## Conclusion
This project transformed my understanding of computer architecture from learning the high-level architecture and system verilog in the lectures to concrete implementation and debugging. Contributing to various modules throughout the different iterations of the CPU we were working on allowed me to build a better understanding of the architecture. 





