# Group 3 RISC-V CPU

## Repository structure:
The repository is comprised of 4 branches:
- main (contains the original single cycle RISC V CPU FIX THIS SO MAIN CONTAINS PIPELINED CACHE)
- Pipelined (contains the pipelined version of our CPU, with the hazard unit)
- Cache (contains the version of the pipelined CPU with cache)
- BranchPrediction - (contains the version of the pipelined CPU with cache and branch prediction)

And branches where team members worked on their seperate work (though this was only used for the single cycle - merges and rebases were adopted after), which have since been deleted.

## Summary:
For this project, our group was able to produce a fully functioning 5-stage pipelined RISC-V CPU with hazard detection for pipelining, as well as an integrated level 1 2-way associative cache. It allows for full implementation of the base level RV32I instructions. We have thus developed 4 CPUs.

The CPU has been tested with meticuolous module by module testing followed by integration testing mostly with the use of Google Test (gtest). For each repo key branch (pipelined, single cycle and cache) the folder tb contains the tests relevant to all seperate .sv files.
We decided to be extremely thourough with testing and verification for predicatibility of outputs in each and every stage. Although some modules were modified after the test was written, testing was still confirmed with GTKWave in the latter case.

## CPU Schematic:
Our full CPU design was based upon the Harris and Harris RISC-V architecture. Below is the diagram that was used as reference for our full design.

![CPU Design](CPU_Diagram.png)
<p align="center">
  <i>Figure1: Pipelined CPU diagram</i>
</p>


## Group details:
| Name           | CID      | GitHub   | Email                     | Link to Personal Statement|
|----------------|----------|----------|---------------------------|--------------|
| Jai Vanketa      | 02564675 | **Cryptxnaut**  | jai.kaza-venkata24@imperial.ac.uk | [Jai's Statement](statements/Jai.md)
| Xabat Eceiza Shen    | 02583557 | **Xabat06** | xabat.eceiza-shen24@imperial.ac.uk | [Xabat's Statement](statements/Xabat.md)
| Vincent Bossard | 02628329 | **TheHappyLife321** | vincent.bossard24@imperial.ac.uk | [Vincent's Statement](statements/Vincent.md)
| Aarush Leekha  | 01902185 | **Koolaroh**  | aarush.leekha24@imperial.ac.uk  | [Ahmed's Statement](statements/Aarush.md)


## Work Split 

We initially allocated work in an evenly manner between members, where each section was mostly standalone and could be completed individually. Later on into the project, when everything started becoming connected and required the combination of sections, the boundaries between who did exactly what became less clear as we had team meetings daily where we all contributed and tried helping each other's parts when needed.

We also implemented scrum sprints into our project management, which demanded discipline, clear goals with clear deadlines, and a commitment to collaboration. This ensured that everything was completed in a timely manner and the project could have constant improvements contributed by all members. 

| File Name     |  Jai  &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;  | Xabat &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;       | Vincent &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;       |  Aarush  &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;        |
|:-------------|:----------------:|:----------:|:------------:|:--------------:|
| All unit tests in single cycle CPU (Folder UnitTests) |  |  | x|
| All unit tests in pipelined cycle CPU (Folder UnitTests) |  |  | x|
| All top tests in single cycle CPU (Folder UnitTests) |  |  | x |
| All top tests in pipelined cycle CPU (Folder UnitTests) |  | x | |
| All tests in cache CPU (Folder UnitTests) | x |  | |
| All tests in pipelined cache branch prediction CPU (Folder UnitTests) | x |  | |
| alu.sv | x |  | |
| alu_tb.cpp & alu_testbench.h |  | | x |
| alu_top.sv |x | |  |
| alu_top_tb.cpp & alu_top_testbench.h | | | x |
| alusrc.sv | x| | |
| alusrc_tb.cpp & alusrc_testbench.h | | | x |
| data_mem.sv |x | | |p
| data_mem_tb.cpp & data_mem_testbench.h | | | x|
| reg_file.sv | x| | |
| reg_file_tb.cpp & reg_file_testbench.h | | | x|
| res_mux.sv |x | | |
| res_mux_tb.cpp & res_mux_testbench.h | | | x|
| FwdA_mux.sv | x| | |
| FwdA_mux_tb.cpp & FwdA_mux_testbench.h | | |x |
| FwdB_mux.sv | x| | |
| FwdB_mux_tb.cpp & FwdB_mux_testbench.h | | | x|
| control_unit.sv | | | |x
| control_unit_tb.cpp & control_unit_testbench.h | | |x |
| cu_pipeline.sv |p | | p|x
| cu_pipeline_tb.cpp & cu_pipeline_testbench.h | | | |
| instr_mem.sv | | | | x
| pc.sv | | x | p|
| pc_tb.cpp & pc_testbench.h | | |x |
| pc_target.sv | | x | |
| pc_target_tb.cpp & pc_target_testbench.h | | | x|
| sign_extend.sv | | p | p|x
| sign_extend_tb.cpp & sign_extend_testbench.h | | p | x|
| hazard.sv |x | p | |
| hazard_unit_tb.cpp & hazard_unit_testbench.h | | | x|
| F_D.sv | p| x | |p
| F_D_tb.cpp & F_D_testbench.h | | x |x |
| D_E.sv |p | x | |p
| D_E_tb.cpp & D_E_testbench.h | | x | x|
| E_M.sv |x | | |p
| E_M_tb.cpp & E_M_testbench.h | | x |x |
| M_W.sv |x | | |p
| M_W_tb.cpp & M_W_testbench.h | | x | x|
| top_fetch.sv | p| x | |
| top_fetch_tb.cpp & top_fetch_testbench.h | | x | |
| top_decode.sv |p | | |x
| top_decode_tb.cpp & top_decode_testbench.h | | x | |
| top_execute.sv |x | | |p
| top_execute_tb.cpp & top_execute_testbench.h | | x | |
| top_memory.sv |p | x | |p
| top_memory_tb.cpp & top_memory_testbench.h | | x | |
| top_writeback.sv | | | |x
| top_writeback_tb.cpp & top_writeback_testbench.h | | x | |
| top.sv (single_cycle cpu)| | x | |
| top_tb.cpp & top_testbench.h| | | |
| top_top.sv (pipelined cpu)|p | p | |p
| F1Assembly.s | | | | x
| data_cache.sv | x| | |
| branch_predictor.sv | x| | |
| cpu_testbench.h, verify.cpp | x| | x|
| f1_vbuddy.cpp | | | x|
| pdf_vbuddy.cpp | | | x|



<i>LEGEND :       `x` = full responsibility;  `p` = partial contribution; </i>


## Major Stages

Below is a directed acyclic graph (DAG) which shows the relationship between the different modules that make up the CPU, as well as how modules were improved and expanded in each stage. 
<img width="1506" height="910" alt="yes" src="https://github.com/user-attachments/assets/89220e64-cb15-4d9a-b78a-c1ced88a51a4" />

<p align="center">
  <i>Figure2: DAG graph</i>
</p>

**Single-Cycle CPU:**

As per the guidelines, we started with Lab4, which was enhanced and built into a complete single-cycle CPU consisting of major stages including the instructionm memory, arithmetic logic unit (ALU), control unit, program counter, register file, and more. 

The program counter stage is pretty standard, where regularly it is incremented by 4, but jumps to a target address when a jump instruction is carried out. 

Instruction Memory - The PC output selects a 32-bit instruction from the instruction ROM. This instruction is then decoded to determine which operation the CPU must perform.

The control unit interprets the instruction’s opcode (and funct3/funct7 fields when needed) and generates all control signals required for the datapath.

The ALU performs arithmetic and logical operations such as: add/subtract , AND/OR, Set-Less-Than (SLT), and branch comparisons (via EQ flag). The result is used for arithmetic instructions, updating the PC, and calculating memory addresses for loads and stores.

The register file provides two read ports and one write port. Register writes occur at the end of each instruction, allowing results to be stored for future use. It was designed so that it writes on the negative clock edge and reads combinationally for ideal functionality and timing. 

**Pipelining and Hazard Handling:**

Once we completed the single-cycle CPU, we were ready to implement pipelining into our CPU. This allows for multiple instructions to be run simultaneously, greatly increasing throughput and shortening the required clock cycle duration. The pipeline was split into 5 stages, namely Fetch, Decode, Execute, Memory, and Writeback, each split by a pipeline register to store values between them.

An issue with pipelining is it introduces data and control hazards, which is why we further implemented a hazard unit to bypass these issues. Though this increases hardware complexity and slightly decreases performance, it is required to ensure correct program execution. The hazard unit consists of stall, forward, and flush logic to solve all hazards from pipelining.

**Cache:**

To improve memory performance, we implemented a 2-way set-associative cache with 8 sets (16 total cache lines) and 4-word blocks. The cache uses a write-back policy with dirty bit tracking, meaning writes update the cache first and only write to main memory when a dirty line is evicted. We implemented Least Recently Used (LRU) replacement to determine which way to evict on a cache miss. The cache operates with a multi-cycle state machine to handle misses and evictions. A critical challenge was ensuring proper cache stall propagation, where all pipeline stages must freeze during multi-cycle cache operations to prevent instruction loss. This required careful timing coordination between the cache's MemReadyM signal and the hazard unit's stall logic, particularly protecting the FlushE signal with ~cacheStall to avoid flushing instructions during ongoing cache operations.

**Branch Prediction**

To reduce control hazard penalties, we implemented a 2-bit saturating counter branch predictor with 256 entries. The predictor uses PC[9:2] for indexing and implements four states: Strongly Not Taken (00), Weakly Not Taken (01), Weakly Taken (10), and Strongly Taken (11). The prediction is made in the Fetch stage and propagated through the pipeline registers (F_D and D_E) to the Execute stage, where the actual branch outcome is compared against the prediction. The 2-bit counter approach is much better than 1-bit predictors because it doesn't change state on a single misprediction, making it more robust for loop exits. Currently, the predictor trains and learns branch patterns but doesn't  steer fetch. Future enhancement would add a Branch Target Buffer (BTB) to cache target addresses, enabling speculative fetch and achieving estimated 40% performance improvement.

## Evidence

### F1 Lights
<https://private-user-images.githubusercontent.com/237000962/525688147-91ccff91-512c-4c40-b44c-e58f3109f80d.mp4?jwt=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJnaXRodWIuY29tIiwiYXVkIjoicmF3LmdpdGh1YnVzZXJjb250ZW50LmNvbSIsImtleSI6ImtleTUiLCJleHAiOjE3NjU1MDc1MjIsIm5iZiI6MTc2NTUwNzIyMiwicGF0aCI6Ii8yMzcwMDA5NjIvNTI1Njg4MTQ3LTkxY2NmZjkxLTUxMmMtNGM0MC1iNDRjLWU1OGYzMTA5ZjgwZC5tcDQ_WC1BbXotQWxnb3JpdGhtPUFXUzQtSE1BQy1TSEEyNTYmWC1BbXotQ3JlZGVudGlhbD1BS0lBVkNPRFlMU0E1M1BRSzRaQSUyRjIwMjUxMjEyJTJGdXMtZWFzdC0xJTJGczMlMkZhd3M0X3JlcXVlc3QmWC1BbXotRGF0ZT0yMDI1MTIxMlQwMjQwMjJaJlgtQW16LUV4cGlyZXM9MzAwJlgtQW16LVNpZ25hdHVyZT00M2NlYmMyNGE4MTk1N2FjYTViMDZiOWU3NDBlNThhMDY3YzMxNzI4YWY0NDYxNTdjODk2MWNlZjRjZDQ4YTIzJlgtQW16LVNpZ25lZEhlYWRlcnM9aG9zdCJ9.Lb_VqVpU7gxnuxh2nbe34pLjRt_58QdrGmzVk0q5crs>

### PDF Function Gaussian:
<https://private-user-images.githubusercontent.com/122975504/525649335-9d2a78a5-10fd-4407-b089-c8572a584584.mp4?jwt=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJnaXRodWIuY29tIiwiYXVkIjoicmF3LmdpdGh1YnVzZXJjb250ZW50LmNvbSIsImtleSI6ImtleTUiLCJleHAiOjE3NjU1MDc1ODgsIm5iZiI6MTc2NTUwNzI4OCwicGF0aCI6Ii8xMjI5NzU1MDQvNTI1NjQ5MzM1LTlkMmE3OGE1LTEwZmQtNDQwNy1iMDg5LWM4NTcyYTU4NDU4NC5tcDQ_WC1BbXotQWxnb3JpdGhtPUFXUzQtSE1BQy1TSEEyNTYmWC1BbXotQ3JlZGVudGlhbD1BS0lBVkNPRFlMU0E1M1BRSzRaQSUyRjIwMjUxMjEyJTJGdXMtZWFzdC0xJTJGczMlMkZhd3M0X3JlcXVlc3QmWC1BbXotRGF0ZT0yMDI1MTIxMlQwMjQxMjhaJlgtQW16LUV4cGlyZXM9MzAwJlgtQW16LVNpZ25hdHVyZT00Njg4ZjliNzc0ZDYwYjIxMjRkOTIxMjg0OTM1MWQxOGI5NDkyOTRiYjIzYmM2NDk2ODIwZDY1ZjAzYzI1MGNlJlgtQW16LVNpZ25lZEhlYWRlcnM9aG9zdCJ9.laxfpA0r52cKkJVej5Zc9KIbTm6_X6_7QFUPsFUDNZk>


## Testing Instructions
>>>>>>> ee08eafcd3efef3432e3590895afc0c03d54c500

### 1. Configure `vbuddy.cfg`

1. Connect the VBuddy hardware (as described in Lab 1 of the course).
2. Identify the serial device name:

```bash
ls /dev/ttyU*
```
Open the file vbuddy.cfg (located inside tb/) and replace its contents with only one line with the device name returned above.

### 2. Shell Script Execution

**NOTE** All scripts must be run from inside the `tb/` directory. Before running any script, execute this 
command.

```bash
cd tb
```

### 3. F1 Program
To test the F1 Program, run the following script:

```bash
./run_f1.sh
```
This script will:

- Assemble F1Assembly.s
- Build and run the CPU using Verilator
- Stream the output (a0) to VBuddy to display the LED pattern

### 4. Running the Reference PDF Program

To run the reference program, you enter the command `./run_pdf.sh` followed by the desired `.mem` file (gaussian/noisy/triangle/sine).

Example: testing with _gaussian.mem_:

```bash
./run_pdf.sh gaussian
```
This script the following:

- loads the selected .mem file into data memory
- assembles PDFAssembly.s into program.hex
- runs the Verilator simulation
- captures the output values of a0 after the build stage completes

### 5. Running the verification tests

```
cd tb
./doit.sh tests/verify.cpp
```
This will:
- Build the CPU testbench using Verilator with verify.cpp
- Run all 5 assembly test programs sequentially:
- 1_addi_bne - Tests ADDI and BNE instructions
- 2_li_add - Tests LI pseudo-instruction and ADD
- 3_lbu_sb - Tests load byte unsigned (LBU) and store byte (SB)
- 4_jal_ret - Tests JAL (jump and link) and RET (return)
- 5_pdf - Tests the complete PDF program with Gaussian data
- Compare the final register state (a0 value) against expected outputs
- Display PASS or FAIL for each test

## Potential Future Improvements

Although we successfully extended our CPU with pipelining, hazard handling, a data cache, and branch prediction, there are several ambitious improvements we would pursue with more time.

- Superscalar Processor 
  - A superscalar processor would allow us to run multiple independent instructions through multiple pipelines at a time, increasing number of instructions per cycle (IPC) and overall CPU performance. Implementing superscalar execution would require additional ALUs and load/store units, more complex dependency checking, multi-issue hazard and forwarding logic, and wider register file ports. While complex, this would dramatically improve performance by leveraging instruction-level parallelism (ILP) that already exists in many programs.

 - Out-of-Order Processor
    - Building on superscalar ideas, an even more advanced improvement would be adding out-of-order execution. This allows the CPU to:
      - Dynamically reorder instructions
      - Execute independent instructions as soon as their operands are ready
      - Avoid unnecessary stalls caused by slow operations (e.g., cache misses)

    Achieving this requires structures such as a reorder buffer, reservation stations, and register renaming. It would significantly increase CPU utilisation and hide latency.
