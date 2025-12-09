#include "verilated.h"
#include "verilated_vcd_c.h"
#include "Vtop.h"
#include "vbuddy.cpp"


// -----------------------------------------------------------------------------
// Initialise memory files exactly like CpuTestbench
// -----------------------------------------------------------------------------
void prepareMemoryForF1() {


    // 2. Copy program.hex to working directory
    std::cout << "Copying program.hex...\n";
    std::ignore = system("cp test_out/F1Assembly/program.hex ./");

    // 3. Create empty data.hex if missing
    std::cout << "Creating clean data.hex...\n";
    std::ignore = system("touch data.hex");
    std::ignore = system("echo \"00000000\" > data.hex");

    // 4. Reset register file (32 registers → 32 hex lines)
    std::cout << "Generating clean reg_file.mem...\n";
    std::ignore = system("printf \"%032x\n%.0s\" 0 {32} > reg_file.mem");
}

#include <iostream>

#define MAX_SIM_CYC 2000000

int main(int argc, char **argv) {




    prepareMemoryForF1();


    Verilated::commandArgs(argc, argv);

    // Create model
    Vtop *top = new Vtop;

    // Enable tracing
    Verilated::traceEverOn(true);
    VerilatedVcdC *tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("top.vcd");

    // Initialize VBuddy
    if (!vbdOpen()) return -1;
    vbdHeader("F1 Lights");
    vbdSetMode(1);
    vbdBar(0);

    // Reset
    top->clk = 0;
    top->rst = 1;
    top->trigger = 0;

    for (int i = 0; i < 10; i++) {
        top->clk = !top->clk;
        top->eval();
        tfp->dump(i);
    }
    top->rst = 0;

    // Simulation main loop
    for (int cycle = 0; cycle < MAX_SIM_CYC; cycle++) {

        std::cout << "PC=" 
          << std::hex  << top->pc_out
          << " a0="
          << std::hex  << top->a0
          << std::dec << std::endl;


        // Toggle clock
        top->clk = !top->clk;
        top->eval();
        tfp->dump(cycle);

        // Interact with VBuddy
        vbdCycle(cycle);

        // Read trigger (button)
        top->trigger = vbdFlag();

        // Output bar (lower 8 bits)
        vbdBar(top->a0 & 0xFF);

        // Hex displays
        vbdHex(3, (top->a0 >> 12) & 0xF);
        vbdHex(2, (top->a0 >> 8) & 0xF);
        vbdHex(1, (top->a0 >> 4) & 0xF);
        vbdHex(0, (top->a0 >> 0) & 0xF);

        if (Verilated::gotFinish()) break;
    }

    vbdClose();
    tfp->close();
    delete top;
    delete tfp;
    return 0;
}
