# Group 3 RISC-V CPU

## Repository structure:
The repository is comprised of 7 branches:
- main (contains the original single cycle RISC V CPU FIX THIS SO MAIN CONTAINS PIPELINED CACHE)
- Pipelined (contains the pipelined version of our CPU, with the hazard unit)
- Cache (contains the version of the pipelined CPU with cache - final)

And branches where team members worked on their seperate work (though this was only used for the single cycle - merges and rebases were adopted after)
- Jai 
- Xabat 
- Vincent
- Aarush

## Summary:
For this project, our group was able to produce a fully functioning 5-stage pipelined RISC-V CPU with hazard detection for pipelining, as well as an integrated 2-way level 1 and 2 cache. It allows for full implementation of the base level RV32I instructions.

The CPU has been tested with meticuolous module by module testing followed by integration testing mostly with the use of Google Test (gtest). For each repo key branch (pipelined, single cycle and cache) the folder tb contains the tests relevant to all seperate .sv files.
We decided to be extremely thourough with testing and verification for predicatibility of outputs in each and every stage. Although some modules were modified after the test was written, testing was still confirmed with GTKWave in the latter case (more on this in LINK).

## CPU Schematic:
Our full CPU design was based upon the Harris and Harris RISC-V architecture. Below is the diagram that was used as reference for our full design.

![CPU Design](CPU_Diagram.png)


## Group details:
| Name           | CID      | GitHub   | Email                     | Link to Personal Statement|
|----------------|----------|----------|---------------------------|--------------|
| Jai Vanketa      | 02031260 | **nlewxxs**  | nl621@imperial.ac.uk   &nbsp; &nbsp; &nbsp; &nbsp;   | [Nik's Statement](statements/Nik.md)
| Xabat Eceiza Shen    | 02583557 | **Xabat06** | xe24@imperial.ac.uk     | [Xabat's Statement](statements/Xabat.md)
| Vincent Bossard | 02628329 | **TheHappyLife321!** | bossardv@gmail.com | [Vincent's Statement](statements/Vincent.md)
| Aarush Leekha  | 01902185 | **Koolaroh**  | ahmedelkouny@hotmail.com  | [Ahmed's Statement](statements/Aarush.md)


## Work Split 

We initially allocated work in an evenly manner between members, where each section was mostly standalone and could be completed individually. Later on into the project, when everything started becoming connected and required the combination of sections, the boundaries between who did exactly what became less clear as we had team meetings daily where we all contributed and tried helping each other's parts when needed.

We also implemented scrum sprints into our project management, which demanded discipline, clear goals with clear deadlines, and a commitment to collaboration. This ensured that everything was completed in a timely manner and the project could have constant improvements contributed by all members. 

| File Name     |  Jai  &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;  | Xabat &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;       | Vincent &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;       |  Aarush  &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;        |
|:-------------|:----------------:|:----------:|:------------:|:--------------:|
| alu.sv |  |  | |
| alu_tb.cpp & alu_testbench.h |  | | x |
| alu_top.sv | | |  |
| alu_top_tb.cpp & alu_top_testbench.h | | | x |
| alusrc.sv | | | |
| alusrc_tb.cpp & alusrc_testbench.h | | | x |
| data_mem.sv | | | |p
| data_mem_tb.cpp & data_mem_testbench.h | | | x|
| reg_file.sv | | | |
| reg_file_tb.cpp & reg_file_testbench.h | | | x|
| res_mux.sv | | | |
| res_mux_tb.cpp & res_mux_testbench.h | | | x|
| FwdA_mux.sv | | | |
| FwdA_mux_tb.cpp & FwdA_mux_testbench.h | | |x |
| FwdB_mux.sv | | | |
| FwdB_mux_tb.cpp & FwdB_mux_testbench.h | | | x|
| control_unit.sv | | | |x
| control_unit_tb.cpp & control_unit_testbench.h | | |x |
| cu_pipeline.sv | | | p|x
| cu_pipeline_tb.cpp & cu_pipeline_testbench.h | | | |
| instr_mem.sv | | | | x
| pc.sv | | x | p|
| pc_tb.cpp & pc_testbench.h | | |x |
| pc_target.sv | | x | |
| pc_target_tb.cpp & pc_target_testbench.h | | | x|
| sign_extend.sv | | p | p|x
| sign_extend_tb.cpp & sign_extend_testbench.h | | p | x|
| hazard.sv | | p | |
| hazard_unit_tb.cpp & hazard_unit_testbench.h | | | x|
| F_D.sv | | x | |p
| F_D_tb.cpp & F_D_testbench.h | | x |x |
| D_E.sv | | x | |p
| D_E_tb.cpp & D_E_testbench.h | | x | x|
| E_M.sv | | | |p
| E_M_tb.cpp & E_M_testbench.h | | x |x |
| M_W.sv | | | |p
| M_W_tb.cpp & M_W_testbench.h | | x | x|
| top_fetch.sv | | x | |
| top_fetch_tb.cpp & top_fetch_testbench.h | | x | |
| top_decode.sv | | | |x
| top_decode_tb.cpp & top_decode_testbench.h | | x | |
| top_execute.sv | | | |p
| top_execute_tb.cpp & top_execute_testbench.h | | x | |
| top_memory.sv | | x | |p
| top_memory_tb.cpp & top_memory_testbench.h | | x | |
| top_writeback.sv | | | |x
| top_writeback_tb.cpp & top_writeback_testbench.h | | x | |
| top.sv (single_cycle cpu)| | x | |
| top_tb.cpp & top_testbench.h| | | |
| top_top.sv (pipelined cpu)| | p | |p
| F1Assembly.s | | | | x

LEGEND :       `x` = full responsibility;  `p` = partial contribution; 


## Major Stages

Below is a directed acyclic graph (DAG) which shows the relationship between the different modules that make up the CPU, as well as how modules are improved and expanded in each stage. 
<img width="1500" height="906" alt="1" src="https://github.com/user-attachments/assets/e2ccdccc-1cb1-44a2-a66e-79c22efc71b3" />


**Single-Cycle CPU:**

As per the guidelines, we started with Lab4, which was enhanced and built into a complete single-cycle CPU consisting of major stages including the arithmetic logic unit (ALU), control unit, and program counter. 

The program counter stage is pretty standard, where regularly it is incremented by 4, but jumps to a certain value when a jump instruction is carried out. 

The control unit

The ALU

**Pipelining and Hazard Handling:**

Once we completed the single-cycle CPU, we were ready to implement pipelining into our CPU. This allows for multiple instructions to be run simultaneously, greatly increasing throughput and shortening the required clock cycle duration. The pipeline was split into 5 stages, namely Fetch, Decode, Execute, Memory, and Writeback, each split by a pipeline register to store values between them.

A downside of pipelining is it introduces data and control hazards, which is why we further implemented a hazard unit to bypass these issues. Though this increases hardware complexity and slightly decreases performance, it is required to ensure correct program execution. The hazard unit consists of stall, forward, and flush logic to solve all hazards from pipelining.

**Cache:**

## Working Evidence



### Videos
**F1 Lights:** 

<video width="600" controls>
  <source src="references/docs/videos/vbuddy_f1Lights.mp4" type="video/mp4">
  Your browser does not support the video tag.
</video>


**PDF function Gaussian:**

<video width="600" controls>
  <source src="references/docs/videos/vbuddyGaussianPDF.mov">
  Your browser does not support the video tag.
</video>


## Potential Future Improvements

We intended to go above and beyond by implementing branch prediction and superscalar processing, but unfortunately did not have enough time to complete them. 

Essentially, branch prediction would allow us to guess the direction of a branch before the actual condition is known, keeping the pipeline full instead of stalling to see which path will be taken. Since delays and mispredicted branchs can be expensive, this would further improve throughput and reduce wasted work.

A superscalar processor would allow us to run multiple independent instructions through multiple pipelines at a time, increasing number of instructions per cycle (IPC) and overall CPU performance.
