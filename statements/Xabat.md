## Contents

## Overview
Due to the collaborative spirit in our group, I contributed to multiple modules in the full RISC-V CPU creation, where I ended up spending most of my time in the pipelining stage. 
Starting with Lab4, I initially focused on the program counter and the sign extend modules, which were fairly straightforward. As we moved onto the pipelining stage of the CPU, that's where I put most of my effor into. I found this to be very engaging due to its ultimate effects which improved the CPU prerformance as a whole. Despite the idea of pipelining not being very advanced, the tangible effects it has on the CPU cannot be emphasized more.

Futher down the line, I also took on the role of writing testbenches, mainly for the integrated pipeline top modules, to guarantee that each staged worked properly. 
I also tried to take on more of a leadership role in the team, setting up team meetings and assigning roles. 

I found this project to be extremely valuable experience for both learning the course content on a deeper level as well as developing important career skills.

## Code
Here, I will explain the key technical work that I did, with related code attached. 

**Program Counter**

The program counter was relatively straightforward to design, despite being an essential part of the CPU. Essentially, the key logic that had to be implemented here was a multiplexer that chooses to either increment regularly or jump to a certain value depending on the immediate coming from the intruction. This is controlled by the control units output. Strictly speaking, jumps in the program counter only occur when the instruction is B-type, JAL or JALR, with the rest producing a regular counter increment. 

It is also worth noting that the program counter increments by 4 since every instruction in RV32I is 4 bytes, and the instruction memory is byte-addressed. Additionally, asynchronous reset was implemented.

In the single-cycle CPU, I had the increment and branch logic under the same module for simplicty. However, this had to be changed due to the pipelining stage implementation, where the program counter register and regular increment happen in the Fetch stage, while branching happens in the Execute stage. The program counter logic didn't need to be changed, except the subtle addition of the enable variable (en) to use as a Stall from the hazard unit. As a result, this is how the final code ended up looking like. (note the naming is slightly different across the modules)

module pc:
```sv
//PC + 4
assign PCPlus4 = PC + 32'd4;

//MUX selection
assign PCNext = PCsrc ? PCBranch : PCPlus4;

//PC Register
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        PC <= {DATA_WIDTH{1'b0}};  //asynchronous reset
    end
    else if (en) begin
        PC <= PCNext;
    end
end
```

module pc_target:
```sv
    always_comb begin
        PCTarget = PC + SignImm;
    end
```


