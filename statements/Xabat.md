# Xabat's Personal Statemeent

Name: Xabat Eceiza Shen

CID: 02583557

GitHub username: Xabat06

## Contents

## Overview
Due to the collaborative spirit in our group, I contributed to multiple modules in the full RISC-V CPU creation, where I ended up spending most of my time in the pipelining stage. 
Starting with Lab4, I initially focused on the program counter and the sign extend modules, which were fairly straightforward. When we completed the single-cycle CPU, I did all the wiring in the top module as well. As we moved onto the pipelining stage of the CPU, that's where I put the majority of my effort into. I found this to be very engaging due to its ultimate effects which improved the CPU prerformance as a whole. Despite the idea of pipelining not being very advanced, the tangible effects it has on the CPU cannot be emphasized more.

Futher down the line, I also took on the role of writing testbenches, mainly for the integrated pipeline top modules, to guarantee that each staged worked properly. 
I also tried to take on more of a leadership role in the team, setting up team meetings and assigning roles. 

I found this project to be extremely valuable experience for both learning the course content on a deeper level as well as developing important career skills.

## Code
Here, I will explain the key technical work that I did, with relevant code attached. 

### Program Counter

The program counter was relatively straightforward to design, despite being an essential part of the CPU. Essentially, the key logic that had to be implemented here was a multiplexer that chooses to either increment regularly or jump to a certain value depending on the immediate coming from the intruction. This is controlled by the control units output. Strictly speaking, jumps in the program counter only occur when the instruction is B-type, JAL or JALR, with the rest producing a regular counter increment. 

It is also worth noting that the program counter increments by 4 since every instruction in RV32I is 4 bytes, and the instruction memory is byte-addressed. Additionally, asynchronous reset was implemented.

In the single-cycle CPU, I had the increment and branch logic under the same module for simplicty. However, this had to be changed due to the pipelining stage implementation, where the program counter register and regular increment happen in the Fetch stage, while branching happens in the Execute stage. The program counter logic didn't need to be changed, except the subtle addition of the enable variable (en) to use as a Stall from the hazard unit. As a result, this is how the final code ended up looking like. (note the naming is slightly different across the modules)

pc logic:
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

pc_target logic:
```sv
    always_comb begin
        PCTarget = PC + SignImm;
    end
```

These commits show how the program counter developed from single-cycle to pipelined cpu: 
[pc_commit1](https://github.com/Cryptxnaut/RISC-V-Team3/commit/7146b88e05fd9e066bc4268cebf8be53726300a5) 
-> 
[pc_commit2](https://github.com/Cryptxnaut/RISC-V-Team3/commit/74a647ed2fd69a8475e143c1f058794c9dd4f646)

### Single-Cycle CPU Top

The top module is a crucial part of the full design, as it connects all the individual submodules together into one large integrated system. Personally, it was also extremely valuable to design since it required me to look into every single module thoroughly. This led me to understand the entire CPU very well as I had to know what everything was reponsible for. Though it took some time to go through it all and match the variables, I learned a lot from it. 

[f5b0029](https://github.com/Cryptxnaut/RISC-V-Team3/commit/f5b00298cfec0dac91d728524852515446191e28)


### Pipeline Registers

Pipelining allows the CPU to work on multiple instructions at the same time by dividing execution into stages, increasing throughput. Moving onto the pipeline stage of the CPU, a couple things had to be implemented, namely the pipeline registers, the rewiring between the modules, and the hazard unit. 

Starting with the pipeline registers, I developed the Fetch-Decode and the Decode-Execute registers, while Jai was in charge of the Execute-Memory and the Memory-Writeback registers. Pipeline registers sit between each stage of the pipeline and store the data, control signals, and instruction fields required for the next stage. As a result, their logic mainly consists of passing on the values of the variables in the previous stage onto the next stage. Due to the Stall and Flush logic from the hazard unit being inputted into these registers, it is important to make sure that the order of their if statements are correct, with the global asynchronous reset being first, followed by Flush, and finally Stall. 

Another thing worth noting is how when a reset or Flush is carried out, the value of the instruction goes to 32'h00000013. This is not a random instruction, but adds 0 to the to the value of the zero register, which is also zero, meaning nothing actually happens during the process. This makes it a good reset value. 

All this can be seen in the code provided below, as well as the respective commits: 

[594b7bf](https://github.com/Cryptxnaut/RISC-V-Team3/commit/594b7bfab474b8ba3f930d13a936c9ee23c29d11)

[fe95ab3](https://github.com/Cryptxnaut/RISC-V-Team3/commit/fe95ab3d19eaab0db3a02778c3806d1eea48b53c)

[4321491](https://github.com/Cryptxnaut/RISC-V-Team3/commit/4321491a372cff3e077c32123b97a61d10264aa2)


F_D register logic:
```sv
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            //asynchronous reset
            InstrD <= 32'h00000013;  // ADDI x0, x0, 0
            PCPlus4D <= 32'b0;
            PCD <= 32'b0;
        end
        else if (clr) begin
            //Flush
            InstrD <= 32'h00000013;  // ADDI x0, x0, 0
            PCPlus4D <= 32'b0;
            PCD <= 32'b0;
        end
        else if (en) begin  //~Stall
            InstrD <= InstrF;
            PCD <= PCF;
            PCPlus4D <= PCPlus4F;
        end
    end
```

D_E register logic:
```sv
    always_ff @(posedge clk) begin //sync enable
        if (clr) begin
            //Flush
            Rs1E <= 5'b0;
            Rs2E <= 5'b0;
            RD1E <= 32'b0;
            RD2E <= 32'b0;
            PCE <= 32'b0;
            RdE <= 5'b0;
            ImmExtE <= 32'b0;
            PCPlus4E <= 32'b0;

            RegWriteE <= 1'b0;
            ResultSrcE <= 2'b00;
            MemWriteE <= 1'b0;
            JumpE <= 1'b0;
            BranchE <= 1'b0;
            BranchIsNE_E <= 1'b0;
            ALUControlE <= 3'b000;
            ALUSrcE <= 1'b0;
        end
        else if (en) begin //~Stall
            Rs1E <= Rs1D;
            Rs2E <= Rs2D;
            RD1E <= RD1D;
            RD2E <= RD2D;
            PCE <= PCD;
            RdE <= RdD;
            ImmExtE <= ImmExtD;
            PCPlus4E <= PCPlus4D;

            RegWriteE <= RegWriteD;
            ResultSrcE <= ResultSrcD;
            MemWriteE <= MemWriteD;
            JumpE <= JumpD;
            BranchE <= BranchD;
            BranchIsNE_E <= BranchIsNE_D;
            ALUControlE <= ALUControlD;
            ALUSrcE <= ALUSrcD;
        end
    end
```

*Note the Decode_Execute register is significantly longer than the Fetch_Decode register as all the control signal values are computed in the Decode stage.*

Further variables were later added to accomodate the cache and branch prediction stages.


### Pipeline Tops

After making all the pipeline registers, it was time to rewire everything. We decided to make a top module for each stage of pipelining for it to be more organized. This also made it easier to test and debug than having just a single top file with everything inside of it. These top modules are essentially just to connect the variables properly across related modules. 

**top_fetch & top_memory**

I was reponsible for the fetch and memory stage tops, while Jai and Aarush wrote the other three. Having the experience from the single-cycle cpu top, this went a lot more smoothly since I already understood all the modules. However, due to modules having constant updates such as the control unit, I had to learn them in real time and add them into the top modules. Furthermore, there were mistakes that I found while going through other members' code, which I fixed and informed them about in a timely manner to make sure they were fixed correctly. 

Below is the code for the memory stage top, as a pretty standard representative of how the top modules look. 

module top_memory:
```sv
module top_memory #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter MEMORY_SIZE = 131072,  //128KB for large datasets like gaussian.mem
    parameter BASE_ADDRESS = 32'h0000_0000,
    parameter WRITE_WIDTH = 5
) (
    input logic clk,
    input logic rst,
    input logic [ADDRESS_WIDTH-1:0] ALUResultM_M,
    input logic [DATA_WIDTH-1:0] WriteDataM,
    input logic [4:0] RdM,
    input logic [DATA_WIDTH-1:0] PCPlus4M,

    input logic RegWriteM,
    input logic [1:0] ResultSrcM,
    input logic MemWriteM,
    input logic [2:0] funct3M,

    output logic [ADDRESS_WIDTH-1:0] ALUResultM_E,
    output logic [DATA_WIDTH-1:0] ALUResultW,
    output logic [DATA_WIDTH-1:0] ReadDataW,
    output logic [4:0] RdW,
    output logic [DATA_WIDTH-1:0] PCPlus4W,

    output logic RegWriteW,
    output logic [1:0] ResultSrcW,
    output logic [4:0] RdM_hu,
    output logic RegWriteM_hu
);

    logic [DATA_WIDTH-1:0] ReadDataM;
    assign ALUResultM_E = ALUResultM_M;

    assign RdM_hu = RdM;
    assign RegWriteM_hu = RegWriteM;

    data_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .MEMORY_SIZE(MEMORY_SIZE),
        .BASE_ADDRESS(BASE_ADDRESS)
    ) data_mem_inst (
        .clk(clk),
        .MemWriteM(MemWriteM),
        .funct3M(funct3M),
        .ALUResultM(ALUResultM_M),
        .WriteDataM(WriteDataM),
        .ReadDataM(ReadDataM)
    );

    M_W #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .WRITE_WIDTH(WRITE_WIDTH)
    ) M_W_inst (
        .clk(clk),
        .rst(rst),
        .RegWriteM(RegWriteM),
        .ResultSrcM(ResultSrcM),
        .ALUResultM(ALUResultM_M),
        .ReadDataM(ReadDataM),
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

```

Here are the commit histories for the other top submodules written by me: 

[5dbcf82](https://github.com/Cryptxnaut/RISC-V-Team3/commit/5dbcf8246d4adebfe3ff8ef560a5a29ac34accdf)

[17e9d88](https://github.com/Cryptxnaut/RISC-V-Team3/commit/17e9d88d84cf4e711e3cbcea0e22640b74ac787b)

**top_top**

After all the pipeline stage tops were complete, I took the responsibility of writing the fully integrated top_top module to connect all the individual top submodules with each other and with the hazard unit. In this process, I truly realized the importance of working in proper steps, building up projects one concrete step at a time. Despite the final top_top taking long enough to integrate already, it would have been unimaginable how long it would have taken without having done the individual top submodules beforehand. In this process, I once again verified that the top submodules from the other members were implemented properly, then connected them together. As can be seen in the 
[commit1](https://github.com/Cryptxnaut/RISC-V-Team3/commit/ed6e634c089b81639e64999575580c8ed1bc34a8), 
[commit2](https://github.com/Cryptxnaut/RISC-V-Team3/commit/1a7c6aa3875970fd5d29564d4464bb077e32e482)
history, many issues across files had to be fixed along with building top_top. 

### Pipeline Top Testbenches

I wrote the relevant testbenches for the pipeline stage top submodules once they were complete. Vincent, our primary "verification" engineer, was busy so I decided to do this part. It was challenging at first to get the hang of how the testbenches were written as well as learning to use Google Test as GTKwave and Vbuddy were used on all my past testbenches. However, Vincent's testbench programs helped significantly to learn gtest and its testbench formats. To guarantee correctness, I tried to implement various different test cases so that nothing would be left out. The testbenches can be seen in in these commit histories:

[top_fetch testbench commit](https://github.com/Cryptxnaut/RISC-V-Team3/commit/21888301b60caa3bb20a881b1dd8c1fc5ee2e977)

[top_decode testbench commit](https://github.com/Cryptxnaut/RISC-V-Team3/commit/8880ad7e380f037a06395d2185d893ba57c2d23a)

[top_execute testbench commit](https://github.com/Cryptxnaut/RISC-V-Team3/commit/a8c1df3084d77e18f99bd34c60b6b41dbebea569)

[top_memory testbench commit](https://github.com/Cryptxnaut/RISC-V-Team3/commit/75f6c913898d4d1a29ab9468fc5aeb41eeadb727)

[top_writeback testbench commit](https://github.com/Cryptxnaut/RISC-V-Team3/commit/75f6c913898d4d1a29ab9468fc5aeb41eeadb727)

There were various issues with the testing, which I initially believed to indicate that the cpu program had mistakes. Eventually, I came to realize that the code was in fact correct and that it was my testbenches that were inserting incorrect expected values. After I realized this, the rest of the testbenches became a lot more straightforward to write. This debugging process further consolidated my knowledge on the cpu modules, as well as testbench design. 

### Partial Contribution

Since I completed the program counter early and the sign extend block feeds directly into the program counter, I helped generate the initial logic for sign extension and made the testbench for the module 
[f7346a3](https://github.com/Cryptxnaut/RISC-V-Team3/commit/f7346a306ccc0e844f1a54ff8b4de344c04a355a). 
However, most of the further developments were done by Aarush and other teammates.

In addition, as the hazard unit is a crucial part of the pipelined cpu, I discovered some of its logic along with Jai, though it was Jai who wrote the code and implemented it. 

## Self-Reflection

### What I learned

This project has been extremely worthwhile and I've learned a lot from it, both in a technical and a group-working standpoint. 

There were various technical skills I developed and enhanced throughout the course of the project. First of all, learning SystemVerilog starting all the way from the basics up to being able to code with it freely and comfortably has been a great achievement. SystemVerilog is the is the industry standard language for developing complex digital electronics. Along with SystemVerilog, this project has taught me the building blocks of a cpu. These combined will surely be helpful in the workplace as a potential software or electronic engineer. 

In addition, I have developed the ability to produce meaningful testbenches and debugging outputs to help me quickly pinpoint issues in a program. Another related aspect to this is how I noticed the real benefit behind coding one step at a time. Doing so allows for everything to be organized and easily trackable. These two skills grouped together will allow me to develop programs in a way that minimizes possible bugs and errors. 

Furthermore, being required to use GitHub for this collaborative project has introduced me to something I have never used in the past. There were multiple issues we encountered on Git, such as being unable to merge due to conflicts, pushing into the incorrect branch, my VSCode (Visual Studio Code) account not being properly synced to GitHub, et cetera. However, what's important is how I learned from all of them and can now use GitHub and its commands better than ever.

Moving onto the teamwork aspect of the project. Ensuring effective communication and everyone having equal contribution to the project was no easy task. By figuring out every member's preferred working style, we were able to fill in each other's weak parts with our strong parts, forming an ideal environment for growth in the group. Working in such a group has strengthened my ability to maximize output according to members' different work styles.

### Mistakes and Potential Improvements

Inevitably, there are always problems and mistakes that arise when working in projects, either individually or in a group. What's important is to learn from them and improve for the future. 

Starting from the technical aspect of building a program, a big issue we had as a team in general was we were trying to rush through all the tasks too quickly, moving onto the next part without having guaranteed the previous stage's legitimacy. This was primarily seen in our transition from the single-cycle cpu to the pipelined cpu, where we started building pipelining on top of the single-cycle cpu without having confirmed everything was already working properly. As a result of that, there were various problems with the single-cycle cpu that we had to change later, and those took significantly longer time to be resolved after all the pipelining was already introduced. Although we did implement this ideology later on in the project, as can be seen from how we decided to do individual pipeline top submodules before the top_top, it would have been a lot more efficient to do so from the start.

Next, we did not include enough comments nor did we agree on naming conventions at the start of the project. They both lie in the same problem of not having a fixed group-wide standard to follow. This ended up becoming inefficient as members had to understand code without the help of comments, and names had to be changed throughout the process and for integration. Though both of these points were mentioned in initial group meetings, they were not fully implemented. It would have been a lot more effective if we emphasized these points from the very beginning.

Finally, the time management and communication in our team outside of team meetings wasn't ideal. Commonly, it would take extended periods of time for members to reply to text messages, and there were cases of members missing the notification of a group meeting due to not having checked the group chat. Ideally, we would have had meetings every single day or every other day from the very beginning of the project. Although we started doing so later on, the time left wasn't as sufficient as we expected, leading up to rushing the work and members working on different stages of the cpu simultaneously. Clearly, it would have been much better practice if we planned out the entire timeline for the project instead of only looking at small individual goals. 
