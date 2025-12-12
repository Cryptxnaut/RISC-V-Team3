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
Then came making it all work with vbuddy. Hours were spent understanding vbuddy screen and hexbar functions in the vbuddy.cpp file- why XOR or AND the led bar ? how to send a buffer to the screen ? I then had to merge this knowledge with the top instance of our DUT and the top->a0, which took a lot of time as well.
F1 lights was functional in a couple of hours. PDF however was very difficult to run on vbuddy. For days, all tests in verify.cpp would pass but just a horizontal line would show on vbuddy. We started to thing our whole implementation of the single cycle CPU had flawed logic, especially for the data_memory which was added much later than everything else (see PERSONAL REFLECITON LINK). Gtkwave even seemed to confirm this, as a0 would stay unasserted until clock cycle 6812 before rising to 0xC8... (screenshot!!). It had even been decided that the CPU was going to be redone, a schedule had been set!
But then I look at the brief again and stumbled upon pdf.readme (file name and link) which befuddled me. I got to understand the nuance of the different memory mapping, the idea of clearing bins, and most importantly... displaying after finishing the histogram.
For days we assumed the program should work like Lab2 sine- nothing scary, just printing. But obviously something was wrong, as both GTKwave and print statements in top.sv (LINK) wrote a0 = 0 for thousands of cycles
-> C++ must wait until the display phase starts!. When a0 starts to change value, that's when displaying should take place!
Auto detection as seen in (CODE LINE) is key as build time depends on the dataset (.mem file)
Also C++ had to slow down plotting, as can only show approx 250 points on the TFT. There came the duality of PDF bins against CPU outputs.
Each bin is printed after a loop of only a few instructions- at ~10ns per instruction, everything finishes in <50 microseconds in sim time.
So if we plotted every a0 change:
graph scrolls too fast → unreadable
only see a blurry mess
PDF shape impossible to see


The every “every 4 bins” trick:
compresses 256 values into a readable window
slows plotting enough for VBuddy to draw
preserves shape of the PDF

So it was key to let simulation run before displaying... indeed, the Pipelined CPU needs approx 1 million cycles to finish PDF build (const int MAX_FUNC_CYC = 1000650;): since:
TABLE OF CYCLE NUMBERS
init = ~80 cycles
build = ≈ 5000 iterations × ~20 cycles each ≈ 100k cycles
plus pipeline stalls, flushes, control hazards
plus branching delays
plus VBuddy output waits

Python plotting was also implemented, to verify results seen on vbuddy.
As other groups noticed, waveforms for triangle and noisy only resembled lines, which we deemed not worthy of including.

- (b) Polishing experience and running of files. Implemented in the bash script a detection of whether the user wanted to run gaussian, noisy or triangle .mem waveform files. Adapted this to the C++ code (see instructions to run LINK)

### Organising folder structure
- (a) Reorganised the folder structure for main (single cycle at the time) and propagated through all branches. Put all unit testbenches in a seperate folder to avoid clutter, rewrote .sh bash files...


## Self-reflection

## What I learnt
- Using git and github. An incredibly valuable skill. Last year for the Year 1 end of year project, I refused to use github and we stuck to whatsapp file exchanges. I thought it was just too complicated. During my summer internship this year, I also had to use git (for bitbucket) and I dreaded it so much that I asked coworkers to do it for me. Being confronted to it during this project was invaluable. I am now proficient in git, know commits, merge, rebases, stashes, branches, commit logs, the theory behind branches with pointers to commits... all that will be extremely useful in my future carreer. I now see the value in github, and for that alone this project was more than worth it.

- Expanding my HDL writing skills, and understanding the CPU architecture in general. While it was suggested to change roles for the full Single Cycle and Pipelined implementation after Lab 4, I decided to stick with the hard bit - testbenches and debugging. Thanks to this, I now understand all components in minute detail as have been forced to test them individually, test them in conjunction of other components, and debug them. I fully understand all their functionality and purpose, even to details like why pipeline register write on an NGT, something a student just coding the module using lectures or Harris & Harris might have glossed over. 
Harris & Harris was of invaluable help throught. Be it through the textbook on computer architecture or his youtube videos, I got to understand everything about the CPU.

- Learning how to integrate a CI/CD pipeline into a project's development, and overall working in a proper coding team, getting a feel for what software engineers do.

-Improve my debugging skills with dummy system verilog outputs to read from the testbenches, or using gtkwave to understand every signal.

-Improved resilience. Drastically. At the start, everything is tested and debugged easily- small units of code are easy to troubleshoot. Debugging the whole CPU is a different story however. Thankfully, with great debugging skills, this didn't take too much time. What seemed never ending is uploading PDF on the Vbuddy. With something so niche, no documentation is to be found anywhere, and, with everygroup doing a different implementation, it is almost impossible to get help on this. For days we were stuck in the darkness of not knowing whether the CPU logic was broken, if the screen were broken, if all 4 of our Vbuddies were broken. Until it dawned upon us that the program took millions of cycles... Nights of toughest struggles, spent understanding how to run the pdf file..

-Team diversity. Though we are all EIE students, it quickly became apparent how traits influenced performance. Those of us who insisted on understanding (Jai and I) where more efficient at debugging, but quite slow. In sharp contrast, Aarush and Xabat, more concerned about efficiency, were able to write system verilog modules fast and well, document code quickly, debug unit testing... ADD

- The importance of **UNDERSTANDING**. Unfortunately, it's something that seems to really be set aside in engineering in general. It's factual, in fact. Simple example could be learning about contour integrals without even knowing what is a polia vector filed in maths. As someone who likes understanding, this project provided me with a complete opposite experience in terms of learning. Indeed, you can only get so far by copying the Harris & Harris design. The Vbuddy PDF program is really a testament to understanding. It requires deep comprehension of how memory works, how the C++ program should execute... things that cannot be done by simple copying. Even the file hierarchy requires profound understanding! It was extremely pleasing to see this dimension to the project. It is clear that Professor Cheung was intentional in the complexity, making it extremely rewarding when success comes around. Getting PDF to run was like solving a puzzle with an unkown piece

### What I would've done differently / Mistakes I made
- First and foremost- jumping the gun from Lab 4 to the single cycle CPU, and not paying enough attention to the format of the submission, unfortunately. After everyone had written their module for lab4, I proceeded to write the unit tests for every module, and then integration tests. At the time, I was unaware of all the necessary formatting. This is because the repo originated from a Lab4 clone. Hence the different testbench .h file for the unit tests (though most have been adapted), and many bugs with data_memory at the start. 
I implemented integration tests for lab4 by hardcoding memory to the corresponding hex codes by hand encoding assembly instructions. Only after 2 weeks did I realise everything had to fit the format for verify.cpp, run through a .sh file, be compiled in that process, and, most difficult, have instruction memory be located right in tb. Moreover, learning about this and testing all 5 asm files, I realised we did not connect data_memory to the rest, and that it wasn't even byte adressed! Hours of HDL module rewriting... and adapting to pipeline and cache branch... so much that could have been avoided by reading the guidelines more clearly and taking the time, not rushing.

-Second: poor git command use. Often, I would just commit and push- no pull request as I thought it was hard, just commits push and pulls. And sometimes even rebases, force push, resets... I didn't utilize the branches enough. Still, I struggle to see what branches are for, as have trouble doing merge pull requests. But, I learned a lot about this in the process, and even researched personally how it all works with the HEAD pointer, untracked commits, orphaned commits etc... to really understand what was going on.

-Third: poor communication and task management at times. As said previously, though we did not have a team manager per say, I supervised operations as the deadline got nearer, fearing we wouldn't have enough time. In that process, I found it difficult to assign tasks to everyone- maybe its' due to the assignment format, or rather how we tackled it. Since we rushed initially, one person was always fixing the current version (eg single cycle) and another fixing the next feauture (eg pipeline or cache). The two other people would attempt to fix vbuddy code and understand file management, though not all of us got to that stage due to the complexity induced.

### Why Building a CPU Mattered
All this being said, a certain satisfaction stems out of me. Though building a CPU is less fun than knowing that you want to understand how computers work, it is extremely rewarding to make one from scratch. 
I remember, not less than 3 weeks ago, when researching "RISC V CPU from scratch" to see what was out there, seeing the video "Building a RISC V CPU from scratch" by BRH - French SoC enjoyer on Youtube (LINK). Though he went on extra steps ie porting on an FPGA, I was impressed at what he had achieved - can attest the comment I left on the video (in french!). I remember the relief he felt as it finally worked, despite days of struggles- he went through the same pains, to see the truth at the end of the tunnel, how the CPU works.

And now, we are here. At that same point, the top of the mountain- a fully functional RISC V CPU, pipelined, with cache.
