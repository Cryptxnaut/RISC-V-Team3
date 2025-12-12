# Vincent Bossard's personal statement

- Name: Vincent Bossard
- CID: 02628329
- GitHub username: TheHappyLife321

| Table of Contents |
|-|
| [Summary](#summary) |
| [Contributions](#contributions) |
| &nbsp;&nbsp;&nbsp;• [Lab 4](#1-lab-4) |
| &nbsp;&nbsp;&nbsp;• [Single Cycle](#2-single-cycle) |
| &nbsp;&nbsp;&nbsp;• [Pipeline and Hazard Unit](#3-pipeline-and-hazard-unit) |
| &nbsp;&nbsp;&nbsp;• [Vbuddy and Software Interactions](#4-vbuddy-and-software-interactions) |
| &nbsp;&nbsp;&nbsp;• [Testbenching as a whole](#testbenching-as-a-whole) |
| &nbsp;&nbsp;&nbsp;• [What are we looking at?](#what-are-we-looking-at) |
| [Self-reflection](#self-reflection) |
| &nbsp;&nbsp;&nbsp;• [What I learnt](#what-i-learnt) |
| &nbsp;&nbsp;&nbsp;• [Mistakes & What I would’ve done differently](#what-i-wouldve-done-differently--mistakes-i-made) |
| [Why building a CPU mattered](#why-building-a-cpu-mattered) |
| [Acknowledgments](#acknowledgments) |
| [Jump to top](#vincent-bossards-personal-statement) |

## Summary

- I acted as verification engineer and testbench manager for both the single-cycle and pipelined versions of our RISC-V CPU. My main responsibility was to ensure correctness through extensive unit testing, integration testing, and debugging of all HDL modules and their interactions, as well as fitting within the project guidelines and overseeing team operations. <br> <br> 

- Across the project, I:

    - developed comprehensive testbenches for every single module (unit testing, in the single cycle CPU and the pipelined version) and wrote integration testbenches for the single cycle CPU and pipelined CPU (top modules)

    - debugged the single-cycle CPU and later the pipelined version using GTKWave, dummy SystemVerilog outputs, and Verilator–C++ integration

    - implemented and tested the F1 lights and Gaussian PDF programs on VBuddy, including writing the supporting C++ drivers

    - wrote, rewrote and extended several CPU components (e.g., data memory with byte/halfword support, expanded control unit) to meet full RV32I and coursework requirements

    - contributed heavily to the pipeline hazard logic and pipelined control unit in collaboration with Jai

    - reorganised the repository structure, testbenches, and scripts to support reliable and ergonomic automated verification across branches by writing new bash scripts

    - coordinated task assignments as the deadline approached to maintain steady progress and workload distribution
    <br> 
- The role of verification required deep understanding of  **`SystemVerilog`**, **`C++`**,  **`Verilator`**, memory organisation, instruction semantics, **`git`** and the Github interface,  **`Bash`** and significantly increased both my debugging ability and architectural understanding, thanks to three incredible sources: [Harris & Harris's Digital Design and Computer Architecture](http://www.r-5.org/files/books/computers/hw-layers/hardware/digital-desigh/David_Harris_Sarah_Harris-Digital_Design_and_Computer_Architecture-EN.pdf), [Patterson & Hennessy's Computer Organization and Design](https://nsec.sjtu.edu.cn/data/MK.Computer.Organization.and.Design.4th.Edition.Oct.2011.pdf) and [Sharrah Harris's incredible youtube series on Digital Design and Computer Architecture Chapter 7: Microarchitecture](https://www.youtube.com/watch?v=lrN-uBKooRY&list=PL7tmPgm4UXW2H4TjkrHvJl6jeyFiM2uE5). I do not regret taking up this role, as I am convinced it builds the soundest understanding of computer architecture- indeed, debugging requires signal tracking in GTKWave, solidifying comprehension, and so does writing c++ drivers for vbuddy (more of this in [Vbuddy and software interactions, development of C++ drivers](#vbuddy-and-software-interactions), [Understanding as a prerequisite](#what-i-learnt)). <br> <br> 
- But, more importantly, being the verification engineer has made me understand computer architecture to a whole new extent. Not only that, it forced me to learn a **LOT** about bash for the .sh files, CLI and file paths for the programs to find appropriate ressources, and, of course, system verilog and its' interactions with c++. 

## Contributions

### (1) Lab 4

- (a) Initially tried writing the sign extend module for single cycle CPU. Was not very proficient in SystemVerilog back then, had trouble understanding wire sizing, parameters, syntax...

- (b) Where things started to take off. After [Xabat06](https://github.com/Xabat06), [Aarush](https://github.com/Koolaroh) and [Jai](https://github.com/Cryptxnaut) wrote their seperate modules, I started unit testing for sign extend and ALU.The inspiration for unit testing came from [Patterson & Hennessy's Computer Organization and Design](https://nsec.sjtu.edu.cn/data/MK.Computer.Organization.and.Design.4th.Edition.Oct.2011.pdf) guide on Hardware and Software Interfaces / Computer architecture, which I heavily relied on for understanding pipeline hazards, timings, bit splits... The book on emphasises building complex hardware systems through modular components such as the ALU, register file, control unit... it insists that modules should be verified individually before integration in hardware pipeline, to mirror industry standard workflows. <br>  <br> 
Unit testing was initially very difficult. Why `top-> <wirename>`? how to define the clock?? so many concepts I had taken for granted in the IAC labs. Writing unit testbenches forced me to delve into the **`C++`**, **`SystemVerilog`** and more importantly **`Verilator`** interactions. <br> 
Learning Google Test was also pivotal, as- though more bulky in size due to `.c` and `.h` files- it allowed clear testing.
What I found amazing with google test was the expected vs true value at the end- something not so easily verified by `GTKWave` when the simulation is 10k cycles long... <br>  <br> 
Being the testbench manager for the single cycle CPU and the pipelined version, I wrote testbenches for all HDL modules in single cycle and pipeline ([86b6ee1](https://github.com/Cryptxnaut/RISC-V-Team3/commit/86b6ee145cd321e7c0cbae750d293534b1c55648) to  [fa7e113](https://github.com/Cryptxnaut/RISC-V-Team3/commit/fa7e113d0fbea6938eceb7a30d6c2ef02c5dc50f), from the first sign extend testbench to the top_testbench working).
Of course, I also carried out integration testing (with Xabat for pipeline, see commit [0436042](https://github.com/Cryptxnaut/RISC-V-Team3/commit/0436042a0baf2ac1fadab0217f8172ed706e1db3) to  [c8051fa](https://github.com/Cryptxnaut/RISC-V-Team3/commit/c8051fa0020a68a519b14fb26244faccb13f6eed) as well as [specific testbenches contributions](#pipeline-and-hazard-unit)).

- (c) Though this was a difficult bit, it proved absolutely necessary - understanding how file paths work for the verilator programs. Such, I managed to write unit testbenches for instruction memory and data memory (note some testbenches are obselete, as were written before massive single cycle overhaul seen in [1409c02](https://github.com/Cryptxnaut/RISC-V-Team3/commit/1409c026bc0790c6bb4853b92ae3b32e4481fdf2)).

- (d) I added the register file to the CPU, linking it with proper file paths:
    ```systemverilog
    //REGISTER FILE --- 
        reg_file #(
            .ADDRESS_WIDTH(ADDRESS_WIDTH),
            .DATA_WIDTH(DATA_WIDTH)
        ) rf_inst (
            .clk(clk),
            .WE3(RegWrite),
            .AD1(rs1),
            .AD2(rs2),
            .AD3(rd),
            .WD3(Result),
            .RD1(ALUop1_raw),
            .RD2(regOp2),
            .a0(a0)
            //.a1(regFile[11]),
            //.a2(regFile[6])
        );
    ```

### (2) Single Cycle
- (a) I ported everything from Lab 4 onto the Single Cycle CPU, but did not take the time to rewrite everything (a huge mistake... see [self-reflection](#self-reflection)). This involved integrating data memory to the CPU, notably.
This was done quite late, which caused many pains down the line in adjusting to the `verify.cpp` format and data_memory integration[(see self-reflection)](#self-reflection) and commits [1409c02](https://github.com/Cryptxnaut/RISC-V-Team3/commit/1409c026bc0790c6bb4853b92ae3b32e4481fdf2) - full data_mem overhaul and `verify.cpp` working. This is because, following the Harris & Harris textbook, we did not take into account byte adressing, which the textbook doesn't mention in the single cycle CPU.

-  (b) rewrote the single cycle data memory to accomodate for byte instructions, such as `LB, LH, LBU, LHU, SH...` by adding a `MemOp` signal to the [single cycle control unit](rtl/control_unit/control_unit.sv) and propagating changes to wiring through top and concerned modules:
```systemverilog
case (MemOp)
            3'b000: RD = {{24{loaded_word[7]}}, loaded_word[7:0]}; //LB load: load a single byte from mem into reg with sign extension!
            3'b001: RD = {{16{loaded_word[15]}}, loaded_word[15:0]}; //LH load: load halfword (2 bytes) with sign extend
            3'b010: RD = loaded_word; //LW
            3'b100: RD = {24'b0, loaded_word[7:0]}; //LBU : load byte UNSIGNED
            3'b101: RD = {16'b0, loaded_word[15:0]}; //LHU: load halfword UNSIGNED
            default: RD = 32'b0;
        endcase
```

- (c) I rewrote the [single cycle control unit](rtl/control_unit/control_unit.sv) to accomodate for AUIPC and JALR instructions, which were not handled beforehand: signals `UsePC, UseZero` and `JALR` had to be added to the control unit, linked to the program counter and top for `4_jal_ret.s` to work (see [1409c02](https://github.com/Cryptxnaut/RISC-V-Team3/commit/1409c026bc0790c6bb4853b92ae3b32e4481fdf2))

- (d) I debugged the entire single cycle CPU with gtkwave and dummy outputs in  [single cycle top module](rtl/top.sv)
    ```systemverilog
    //DEBUGGING
    initial begin
        $display("=== CPU STARTING ===");
    end

    always @(posedge clk) begin
        if (!rst & PC<30) begin
            $display("Cycle: PC=%h, instr=%h, a0=%h", PC, instr, a0);
            $display("I-type imm = %h for instruction %h", ALUop1, instr);
        end
    end

    //outputs below are for testing purposes, to open these buses to verilator
    //note a0= reg10, defined as IO in whole CPU
    output logic [31:0] pc_out,
    output logic [31:0] reg6,
    output logic [31:0] reg11,
    output logic [31:0] PCSrc_testing
    ```
    So that Verilator would print values of different signals and their expected values (very useful functionality from Google Test!)
    Later, these changes propagated through the pipelined version and the pipelined with cache and branch prediction version as well.

- (e) I adapted our single cycle CPU to the verification.cpp format Professor Cheung imposed, which proved to be quite **the** challenge (see [self-reflection](#self-reflection)), notably because of initial word adressing for memory, flawed logic in `JALR` and `AUIPC` instructions. 

- (f) I wrote the [f1_vbuddy.cpp](tb/f1_vbuddy.cpp) and [pdf_vbuddy.cpp](tb/pdf_vbuddy.cpp) files for testing [F1Assembly.s](tb/asm/f1Assembly.s) and [PDFAssembly.s](tb/asm/PDFAssembly.s) on the Vbuddy (note: PDFAssembly.s is the exact same as 5_pdf.s, we did not change the file). For a much more detailed description of what writing the c++ drivers entailed see [Vbuddy and Software Interactions](vbuddy-and-software-interactions).

- (g) I helped fixed issues/ debug/ rewrote (more on this in the [contributions](#pipeline_and_hazard_unit)) in the pipelined version of the CPU with Jai (see commit [40a259](https://github.com/Cryptxnaut/RISC-V-Team3/commit/40ae2599c0f7e97263164874d067327d60d112fe)), notably with hazard unit logic and the pipelined control unit. As for the single cycle, this version involved adding signal `MemOp`, but also `BranchIsNE` and other signals ([c8051fa]https://github.com/Cryptxnaut/RISC-V-Team3/commit/c8051fa0020a68a519b14fb26244faccb13f6eed).

### (3) Pipeline and Hazard Unit
- (a) I debugged and wrote all testbenches for the modules in the Pipeline branch apart from the top modules (commits in [Summary](#summary)), which were handled by Xabat. It was much easier to write testbenches this time, because I had an extremely good grasp at how they work given I wrote 10+ for the single cycle version. The main difference was the negedge/ NGT for the pipeline register saves, but other than that quite smooth sailing. <br>
Generally, the pipelined version exhited the same bugs as the single cycle version so changes from the basic CPU were propagated through to pipeline (and cache as well).

### (4) Vbuddy and Software Interactions
- (a) Probably the **hardest** bit all things considered. Updating our code to the verify.cpp format took a long time already, but didn't prepare us for this. I had to learn bash in a couple days on my own, as well as Verilator command writing, which isn't very detailed online nor in the onlectures...
The main problem I faced (more on this in [personal reflection](#self-reflection)) is that there is _so much under the hood_ for compilation. In lectures or labs, we take for granted the ./doit.sh that miraculeously works everytime... but this was a whole different story - so many files to manage, not in the same folder, and barely ANY guidance from verilator on if it managed to read the file or not.  <br> Understanding the directory structure/hierarchy and how it related to Verilator compilation took a day alone- when everything just _works_ in labs, you don't try to understand from where the .sh is executing! <br> <br>
Then came making it all work with vbuddy. Hours were spent understanding vbuddy screen and hexbar functions in the vbuddy.cpp file- why XOR or AND the led bar ? how to send a buffer to the screen ? I then had to merge this knowledge with the top instance of our DUT and the top->a0, which took a lot of time as well. <br>
F1 lights was functional in a couple of hours. PDF however was very difficult to run on vbuddy. For days, all tests in verify.cpp would pass but just a horizontal line would show on vbuddy. <br>
We started to think our whole implementation of the single cycle CPU had flawed logic, especially for the data_memory which was added much later than everything else (see [Single Cycle Implementation](#2-single-cycle)). 
Gtkwave even seemed to confirm this, as a0 would stay unasserted until clock cycle 6812 before rising to 0xC8, indicating that logic was flawed somewhere (see image below). <br>
**It had even been decided that the CPU was going to be redone, a schedule had been set!**
But then I look at the brief again and found the [reference program PDF explanation file](https://github.com/EIE2-IAC-Labs/Project_Brief/blob/main/tb/reference/Reference_Prog.pdf). <br>
 I got to understand the nuance of the different memory mapping, the idea of clearing bins in a histogram, and most importantly... displaying after finishing the histogram. <br><br>
For days we assumed the program should work like Lab2 sine, printing from memory. This didn't work, as GTKWave showed a0 = 0 for thousands of cycles.
-> C++ must wait until the display phase starts!. When a0 starts to change value, that's when displaying should take place!
Auto detection as seen in `if (!display && top->a0 != prev_a0)` ([pdf_vbuddy.cpp](https://github.com/Cryptxnaut/RISC-V-Team3/blob/main/tb/pdf_vbuddy.cpp)) is key as build time depends on the dataset (.mem file).
Also, C++ had to slow down plotting, as we can only show ~250 points on the TFT. There came the duality of PDF bins against CPU outputs!!
Each bin is printed after a loop of only a few instructions- at ~10ns per instruction and everything finishes in <50 microseconds in sim time (measured upon testing). <br>
Hence, if we plotted every a0 change:
the graph would scroll too fast, and would be unreadable. We would only see a blurry mess, the PDF shape impossible to see.
Hence the every 4 epochs method! It compresses 256 values into a readable window, slows plotting enough for VBuddy to draw, preserving the shape of the PDF. <br><br> 
So it was key to let simulation run before displaying!... indeed, the Pipelined CPU needs approx 1 million cycles to finish PDF build (NOOPS considered - `const int MAX_FUNC_CYC = 1000650;`). A breakdown to understand better:
#### PDF Cycle Breakdown
| Stage / Component                       | Estimated Cycles                     | Notes |
|-----------------------------------------|--------------------------------------|-------|
| **Initial setup**                       | ~80 cycles                           | Loading constants, clearing registers |
| **PDF build loop**                      | ~100,000 cycles                      | ~5000 iterations × ~20 cycles each |
| **Pipeline stalls & flushes**           | Variable (significant)               | Due to load–use hazards, control hazards |
| **Branching delays**                    | Variable                             | Jumps, branch mispredictions |
| **VBuddy output wait cycles**           | Variable                             | Required for stable display timing |

**Total estimated cycles:** ≈ **1,000,000+**

    And as for comparing to the cached version, adding cache increased the total cycle count in our design. Since we only implemented a memory model of  single-cycle data memory, the cache introduced tag-check overheads and miss-refill penalties without providing real latency reduction (to fix if this project was to be done again!). <br>
    Therefore, although the cache does not change the instruction count, it increases the overall execution time — exactly as discussed in the project brief.

I also wrote a python script to verify the results seen on Vbuddy, [plot_pdf.py](https://github.com/Cryptxnaut/RISC-V-Team3/blob/main/tb/plot_pdf.py).
```python
import matplotlib.pyplot as plt
import numpy as np

# Load the 65000-bin PDF from pdf_output.txt (one value per line)
data = []
with open("pdf_output.txt") as f:
    for line in f:
        try:
            data.append(int(line.strip()))
        except:
            pass

# Only keep the last 65000 values (the real histogram)
if len(data) > 65000:
    data = data[-65000:]

x = np.arange(65000)
y = np.array(data)

plt.figure(figsize=(10,4))
plt.plot(x, y, linewidth=2)
plt.title("PDF Output (Histogram)")
plt.xlabel("Value (0–255)")
plt.ylabel("Count")
plt.grid(True)
plt.tight_layout()

plt.savefig("pdf_plot.png")
print("Saved plot to pdf_plot.png")
plt.show()
```

    For the triangle and noisy datasets, the histogram values are much more uniform, so the displayed PDF appears visually flat on VBuddy. Although the display was less illustrative than the Gaussian case, the underlying numerical output was correct and verified using the Python plotting script.

- (b) Polishing experience and running of files. Implemented in the bash script a detection of whether the user wanted to run gaussian, noisy or triangle .mem waveform files. Adapted this to the C++ code (see instructions to run LINK)

### Organising folder structure
- (a) Reorganised the folder structure for main (single cycle at the time) and propagated through all branches. Put all unit testbenches in a seperate folder to avoid clutter, rewrote .sh bash files...
Evidence of the user simplification to run a specific pdf:
```bash
DATAFILE="$1" 

#if user enters null input after the bash execute
if [[ -z "$DATAFILE" ]]; then
    echo "Usage: ./run_pdf.sh <gaussian|triangle|sine|noisy>"
    exit 1
fi

# Append .mem if the user didn't include it
if [[ "$DATAFILE" != *.mem ]]; then
    DATAFILE="${DATAFILE}.mem"
fi

# Check file exists
if [[ ! -f "tests/reference/$DATAFILE" ]]; then
    echo "ERROR: tests/reference/$DATAFILE not found!"
    exit 1
fi

echo "Running PDF using data file: $DATAFILE"

./assemble.sh asm/5_pdf.s
```
and 
``` cpp
void loadDataFile(const std::string &file) {
    std::string cmd = "cp " + file + " data.hex";
    std::ignore = system(cmd.c_str());
}
```
in C++.
See [pdf_vbuddy.cpp](https://github.com/Cryptxnaut/RISC-V-Team3/blob/main/tb/pdf_vbuddy.cpp) and [run_pdf.sh](https://github.com/Cryptxnaut/RISC-V-Team3/blob/main/tb/run_pdf.sh) as well as related commits:[705229e](https://github.com/Cryptxnaut/RISC-V-Team3/commit/705229e86cbc4e3c290b06a0aaf0c0915e92d681).

### Testbenching as a whole
- This section simply to provide guidance on the testbenches, all located in the `UnitTest` folder within `tests` (in `tb`). **_Special care has been brought to code readability, which is why all test benches have a clear functionality description in the `/*Verifies*/` comment at the top of the corresponding `.c` file_** 

Sample workflow for testbenching:
The `alu_testbench.h` file:
```cpp
#pragma once
#include "base_testbench.h"
class AluTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->ALUop1 = 0;
        top->ALUop2 = 0;
        top->ALUctrl = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void ALU_Addition() {
        initializeInputs();
        top->ALUop1 = 10;
        top->ALUop2 = 5;
        top-> ALUctrl = 0b000;
        evaluate();
        EXPECT_EQ(top->ALUout, 15);
        EXPECT_EQ(top->EQ, 0);
    }

    void ALU_Substraction() {
        initializeInputs();
        top->ALUop1 = 10;
        top->ALUop2 = 5;
        top-> ALUctrl = 0b001;
        evaluate();
        EXPECT_EQ(top->ALUout, 5);
        EXPECT_EQ(top->EQ, 0);
    }

    void ALU_ANDOROperations(){
        initializeInputs();
        top->ALUop1 = 0b1100;
        top->ALUop2 = 0b1010;
        top-> ALUctrl = 0b010;
        evaluate();
        EXPECT_EQ(top->ALUout, 0b1000);
        top->ALUctrl = 0b011;
        evaluate();
        EXPECT_EQ(top->ALUout, 0b1110);
    }

    void ALU_Comparison(){
        initializeInputs();
        top->ALUop1 = 5;
        top->ALUop2 = 10;
        top-> ALUctrl = 0b100;
        evaluate();
        EXPECT_EQ(top->ALUout, 1);
        top->ALUop1 = 10;
        top->ALUop2 = 5;
        evaluate();
        EXPECT_EQ(top->ALUout, 0);
    }

    void ALU_EQFlag(){
        initializeInputs();
        top->ALUop1 = 7;
        top->ALUop2 = 7;
        evaluate();
        EXPECT_EQ(top->EQ, 1);
        top->ALUop2 = 8;
        evaluate();
        EXPECT_EQ(top->EQ, 0);
    }
    
    void ALU_Default(){
        initializeInputs();
        top-> ALUctrl = 0b111;
        evaluate();
        EXPECT_EQ(top->ALUout, 0);
    }
};
```

The `alu_tb.cpp` file:
```cpp
#include "alu_testbench.h"
unsigned int ticks = 0;

/*
Verifies:
-Correct adding
-Correct substracting
-Correct bitwise and
-Correct bitwise or
-Correct Comparison
-Default failsafe
*/

TEST_F(AluTestbench, ALU_Addition){
    ALU_Addition();
}

TEST_F(AluTestbench, ALU_Substraction){
    ALU_Substraction();
}

TEST_F(AluTestbench, ALU_ANDOROperations){
    ALU_ANDOROperations();
}

TEST_F(AluTestbench, ALU_Comparison){
    ALU_Comparison();
}

TEST_F(AluTestbench, ALU_EQFlag){
    ALU_EQFlag();
}

TEST_F(AluTestbench, ALU_Default){
    ALU_Default();
}


The `alu.sv` file:
```systemverilog
module alu#(
    parameter DATA_WIDTH = 32,
    parameter CONTROL_WIDTH = 3
)(
    input logic [DATA_WIDTH-1:0] ALUop1,
    input logic [DATA_WIDTH-1:0] ALUop2,
    input logic [CONTROL_WIDTH-1:0] ALUctrl,
    output logic [DATA_WIDTH-1:0] ALUout,
    output logic EQ
);
    always_comb begin
        case(ALUctrl)
            3'b000: ALUout = ALUop1 + ALUop2;
            3'b001: ALUout = ALUop1 - ALUop2;
            3'b010: ALUout = ALUop1 & ALUop2;
            3'b011: ALUout = ALUop1 | ALUop2;
            3'b100: ALUout = ($signed(ALUop1) < $signed(ALUop2)) ? 32'd1 : 32'd0;
            default: ALUout = 0;
        endcase
        EQ = (ALUop1 == ALUop2);
    end
endmodule
```

Explanation: <br>
- `alu_testbench.h` instantiates class `AluTestBench` inherited from class `BaseTestBench` from header file `base_testbench.h`. <br>
- Class `AluTestBench` states all functions public to run them for a .cpp file. <br>
function `initializeInputs()` is present in all testbenches. It sets the inputs with the top-> <inputnametosvmodule>. <br>
    - It's override attribute means it runs no matter what the program specified demands from the function.<br>
- `evaluate()` is a base function for evaluating, using `eval()` from Verilator. <br>
- `dump()` is just for the vcd file waveform.<br>
- All the `void` functions are for the tests. They set specific inputs, `evaluate()` and run an equality check with the Google Test method `EXPECT_EQ()` <br>
- If the test fails, `EXPECT_EQ()` prints the true value of the signal compared to the obtained- great for debugging!<br>
- All tests are run in the `.cpp` files, which imports all functions (imports header file).<br>
    - Then Google Tests are ran with `TEST_F`, where the class from which the function stems from is specified, as well as the name and running of the function.<br>
- Another variant is the clock usage: 
```cpp
void clock() {
        // Falling edge
        top->clk = 0;
        evaluate();
        // Rising edge
        top->clk = 1;
        evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; i++) clock();
    }
```
It is very important to note that this setup will evaluate a PGT! must reverse the top->clk assignment for NGT evaluation!

And reading from a file (as seen in [reg_file_testbench.h](https://github.com/Cryptxnaut/RISC-V-Team3/blob/main/tb/tests/UnitTests/reg_file_testbench.h))
```cpp
RegFileTestbench() {
    std::ifstream infile("../rtl/alu/reg_file.mem");
    std::string line;
    while (std::getline(infile, line)) {
        if (line.empty()) continue;
        uint32_t val = std::stoul(line, nullptr, 16);
        expectedRegs.push_back(val);
    }
    // pad to 32 registers if file is shorter
    while (expectedRegs.size() < 32)
        expectedRegs.push_back(0);
}
```

### What are we looking at?
Seeing as the Harris & Harris implementation was different, mainly due to non byte addressing, it was decided to make a schematic of what was to be implemented:
Initially, we had the simple Harris & Harris design in mind, which I wrote by hand to understand all the connection:
| **Initial Single Cycle** | **Prototype Single Cycle** |
|--------------------------|----------------------------|
| ![](../references/docs/images/initialsinglecycle.jpeg)<br>_Early simplified conceptual layout_ | ![](../docs/references/images/prototypesinglecycle.jpeg)<br>_Refined implementation diagram_ |
We ended up by implementing the above (some wires are not represented for readability). This was extremely helpful to understand the single cycle CPU!

 For pipelined (and cache) though, strict following of Harris & Harris's implementation worked fine so we followed this diagram:
![Prototype Pipeline Cycle](../references/docs/images/pipelineddesign.png).

## Self-reflection 

## What I learnt
- Using **`git`**, **`markdown`** and github. An incredibly valuable skill. During my summer internship this year, I had to use git (for bitbucket) and I dreaded it so much that I asked coworkers to do it for me. <br>
Being confronted to it during this project was invaluable. I am now proficient in git, know commits, merge, rebases, stashes, branches, commit logs, the theory behind branches with pointers to commits... all that will be extremely useful in my future carreer. I now see the value in github, and for that alone this project was more than worth it.

- Expanding my HDL writing skills, and understanding the CPU architecture in general. While it was suggested to change roles for the full Single Cycle and Pipelined implementation after Lab 4, I decided to stick with the hard bit - testbenches and debugging. <br> Thanks to this, I now understand all components in minute detail as have been forced to test them individually, test them in conjunction of other components, and debug them.<br>
 I fully understand all their functionality and purpose, even to details like why pipeline register write on an NGT, something a student just coding the module using lectures or Harris & Harris might have glossed over. <br> 
Again, Harris & Harris was of invaluable help throught. Be it through the textbook on computer architecture or his youtube videos, I got to understand everything about the CPU.

- Learning how to integrate a CI/CD pipeline into a project's development and its' set template, and overall working in a proper coding team, getting a feel for what software engineers do. 

- Improve my debugging skills with dummy system verilog outputs to read from the testbenches, or using gtkwave to understand every signal.

- Grew resilience. Drastically. At the start, everything is tested and debugged easily- small units of code are easy to troubleshoot. Debugging the whole CPU is a different story, however. Thankfully, with great debugging skills, this didn't take too much time. What seemed never ending is uploading PDF on the Vbuddy. <br>
With something so niche, no documentation is to be found anywhere, and, with every group doing a different implementation, it is almost impossible to get help on this. <br>
For days we were stuck in the darkness of not knowing whether the CPU logic was broken, if the screen were broken, if all 4 of our Vbuddies were broken. Until it dawned upon us that the program took millions of cycles... <br>
Nights of toughest struggles, spent understanding how to run the pdf file... (more on this in [Vbuddy and Software Integration](#4-vbuddy-and-software-interactions)).

- Team diversity. Although we are all EIE students, it quickly became clear that our different working styles complemented each other. <br>
Jai and I tend to prioritise deep understanding, which made us particularly effective at debugging and diagnosing subtle architectural issues, even if this approach was sometimes slower. <br>In contrast, Aarush and Xabat work with a strong focus on speed and implementation efficiency - they were able to produce SystemVerilog modules rapidly, document them clearly, and link them together in top files.<br>
This diversity of approaches proved valuable: rapid implementation paired with thorough verification allowed the team to progress steadily while maintaining reliability.

- The importance of **UNDERSTANDING**. Unfortunately, it's something that seems to really be set aside in engineering in general... It's a fact. A simple example could be learning about contour integrals in maths without even knowing what a polya vector field is. Or, assuming a system is unstables if it's transfer functions has poles outside the unit circle in the s plane... So much is studied for applications, but never comprehension. Simple replication. <br><br>
As someone who likes understanding, this project provided me with a complete opposite experience in terms of learning. Indeed, you can only get so far by copying the Harris & Harris design. The Vbuddy PDF program is really a testament to understanding, and byte addressing isn't included in Harris & Harris. It requires deep comprehension of how memory works, how the C++ program should execute... things that cannot be done by simple copying. Even the file hierarchy requires profound understanding! <br><br>
It was extremely pleasing to see this dimension to the project. It is clear that Professor Cheung was intentional in the complexity, making it extremely rewarding when success comes around. Getting PDF to run on Vbuddy was like solving a puzzle with an unkown piece, trying to uncover the truth when it is so far yet so close...

### What I would've done differently / Mistakes I made
- (a) First and foremost - jumping the gun from Lab 4 to the single cycle CPU, and not paying enough attention to the format of the submission. After everyone had written their module for lab4, I proceeded to write the unit tests for every module, and then integration tests, on the model of Lab4. <br>
 At the time, I was unaware of all the necessary formatting. This is because the repo originated from a Lab4 clone. Hence the different testbench .h file for the unit tests (though most have been adapted), and many bugs with data_memory at the start.<br><br>
At the start, I implemented integration tests for lab4 by hardcoding memory to the corresponding hex codes by hand encoding assembly instructions... Only after 2 weeks did I realise everything had to fit the format for verify.cpp, run through a .sh file, be compiled in that process, and, most difficult, have instruction memory be located right in the tb folder. <br>
Moreover, learning about this and testing all 5 asm files, I realised we did not connect data_memory to the rest, and that it wasn't even byte adressed! Hours of HDL module rewriting... and adapting to pipeline and cache branch... so much that could have been avoided by reading the guidelines more clearly and taking the time, not rushing.

- (b) Second: poor git command use. 
At the start of the project, my use of Git was admittedly inefficient. I often used simple `commit` and `push` operations without creating `pull requests`, as I initially found PRs and `merge` workflows intimidating— especially when encountering `merge conflicts`, that have to be resolved in text editor VIM- quite the struggle! <br>
I also experimented with more advanced commands such as `rebase`, `reset`, and occasionally `push --force`, sometimes without fully understanding their implications on shared history. In hindsight, I should have made greater use of feature branches rather than working directly on `main`.
However, this became an important learning experience. <br>
To avoid repeating mistakes, I took time to study how Git actually works under the hood — the role of the `HEAD` pointer, detached states, orphan commits, staging vs. working tree, and how rebasing rewrites commit history.
By the end of the project, I had a much clearer understanding of safe Git workflows, branching strategies, and collaborative version control practices, which I now consider one of the most valuable skills gained from this coursework. 

- (c) Third: poor communication and task management at times. As said previously, though we did not have a team manager per say, I supervised operations as the deadline got nearer, fearing we wouldn't have enough time. In that process, I found it difficult to assign tasks to everyone- maybe its' due to the assignment format, or rather how we tackled it. <br>
Since we rushed initially, one person was always fixing the current version (eg single cycle) and another fixing the next feauture (eg pipeline or cache). The two other people would attempt to fix vbuddy code and understand file management, though not all of us got to that stage due to the complexity induced.

- (d) Fourth: not using problem classes enough. I'm an independent learner- I learn better on my own, with Youtube, AI tools, lecture revision... but for specific parts of the assignment, such as running PDF on Vbuddy, there is simply no ressource online for that, and it wasn't covered in lectures.
 <br> Going to the lab sessions would have been extremely helpful as GTAs/UTAs/ Professor Cheung could have shown us how to run the PDF on Vbuddy.  <br>
Next time, I would aim to finish earlier so we still have time to ask questions in problem classes if task completion fails.

### Why Building a CPU Mattered
All this being said, a certain satisfaction stems out of me. Though building a CPU is more work than knowing that you want to understand how computers work, or pretend to know how they work, it is extremely rewarding to make one from scratch. <br>
I remember, not less than 3 weeks ago, when researching "RISC V CPU from scratch" to see what was out there, watching the video [Building a RISC V CPU from scratch](https://www.youtube.com/watch?v=ix8vlIM7Iv8) by BRH - French SoC enjoyer.<br>
 Though he went on extra steps ie porting on an FPGA, I was impressed at what he had achieved - can attest the comment I left on the video (in french!). <br>
 I remember the relief he express as it finally worked, despite days of struggles- he went through the same pains, to see the truth at the end of the tunnel, how the CPU works. <br>

--- 

And now, we are here. At that same point, the top of the mountain- a fully functional RISC V CPU, to which we have added pipelining, cache, and branch prediction for ultimate instruction efficiency. 

### Acknowledgments
I would like to express my deepest gratitude to my co debugger / Vbuddy tester [Jai](https://github.com/Cryptxnaut), with whom I spent hours trying to understanding how to print PDF on the CPU and debug the single cycle CPU and pipelined CPU.  


[Jump to top](#vincent-bossards-personal-statement)
