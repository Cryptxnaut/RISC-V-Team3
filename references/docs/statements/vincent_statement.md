# Vincent Bossard's personal statement

- Name: Vincent Bossard
- CID: 02628329
- GitHub username: TheHappyLife321!

| Table of Contents |
|-|
| [Summary](#summary) |
| [Contributions](#contributions) |
| [Self-reflection](#self-reflection) |
| [Extra notes](#extra-notes) |

## Summary

- I was the testbench manager for the single cycle CPU and the pipelined testbench manager. I wrote testbenches for all HDL modules in single cycle and pipeline, as I believe that unit testing is essential for potential production. Of course, I also carried out integration testing (with Xabat for pipeline, see CONTRIBUTIONS TABLE LINK).
- I scaled lab4 to the single cycle CPU, though quite late, which caused many pains down the line (LINK SEE SELF REFLECTION)
- I debugged the entire single cycle CPU with gtkwave and dummy outputs in top.sv (LINK, see comments). 
- I wrote the f1_vbuddy.cpp and pdf_vbuddy.cpp (LINK) files for testing F1Assembly.s (LINK) and PDFAssembly.s (LINK) on the Vbuddy.
- I helped fixed issues/ debug/ rewrote (more on this in Contributions (LINK))in the pipelined version of the CPU with Jai, notably with hazard unit logic and the pipelined control unit.
- But, more importantly, being the verification engineer has made me understand computer architecture to a whole new extent. Not only that, it forced me to learn a LOT about bash for the .sh files, CLI and file paths for the programs to find appropriate ressources, and, of course, system verilog and its' interactions with c++.
)

## Contributions

### (1) Lab 4
- (a) Initially tried writing the sign extend module for single cycle CPU. Was not very proficient in SystemVerilog back then, had trouble understanding wire sizing, parameters, syntax...
- (b) Where things started to take off. After Xabat (LINK), Aarsuh (LINK) and Jai (LINK) wrote their seperate modules, I started unit testing for sign extend and ALU.
The inspiration for unit testing came from Patterson & Hennessy's Computer Organization and Design (LINK) guide on Hardware and Software Interfaces / Computer architecture, which I heavily relied on for understanding pipeline hazards, timings, bit splits... The book (FIND BETTER WORD) emphasises building complex hardware systems through modular components such as the ALU, register file, control unit... it insists that modules should be verified individually before integration in hardware pipeline, to mirror industry standard workflows.
Unit testing was initially very difficult. Why top-> pointers? how to define the clock? so many points I had taken for granted in the IAC labs. Writing unit testbenches forced me to delve into the c++, SystemVerilog and more importantly verilator interactions. Learning Google Test was also pivotal, as, though more bulky in size due to .c and .h files, it allowed clear testing.
What I found amazing with google test was the expected vs true value at the end- something not so easily verified by gtkwave when the simulation is 10k cycles long...
- (c) Though this was a difficult bit, it proved absolutely necessary - understanding how file paths work for the verilator programs. Such, I managed to write unit testbenches for instruction memory and data memory (though now obselete, visible on this commit LINK)

### (2) Single Cycle
- (a) I ported everything from Lab 4 onto the Single Cycle CPU, but did not take the time to rewrite everything (a huge mistake... see self reflection LINK). As always, I wrote unit testbenches for all new components, ie data_mem, write_back mux (in top.sv LINK). I also wrote write_back_mux, though not very difficult.
- (b) I adapted our single cycle CPU to the verification.cpp format Professor Cheung imposed, which proved to be quite **the** challenge (see self reflection LINK). 

### (3) Pipeline and Hazard Unit
- (a) I debugged and wrote all testbenches for the modules in the Pipeline branch (LINK) apart from the top modules, which were handled by Xabat. It was much easier to write testbenches this time, because I had an extremely good grasp at how they work given I wrote 10+ for the single cycle version. The main difference was the negedge/ NGT for the pipeline register saves, but other than that quite smooth sailing.

### (4) Vbuddy and Software Interactions
- (a) Probably the **hardest** bit all things considered. Updating our code to the verify.cpp format took a long time already, but didn't prepare us for this. I had to learn bash in a couple days on my own, as well as Verilator command writing, which isn't very detailed online nor in the onlectures...
The main problem I faced (more on this in personal reflection LINK) is that there is _so much under the hood_ for compilation. In lectures or labs, we take for granted the ./doit.sh that miraculeously works everytime... but this was a whole different story - so many files to manage, not in the same folder, and barely ANY guidance from verilator on if it managed to read the file or not. Understanding the directory structure/hierarchy and how it related to Verilator compilation took a day alone- when everything just _works_ in labs, you don't try to understand from where the .sh is executing!
Then came making it all work with vbuddy. Hours had to be spent understanding in the vbuddy.cpp file 