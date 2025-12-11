#include <iostream>
#include <fstream>
#include <string>

#include "verilated.h"
#include "verilated_vcd_c.h"
#include "Vtop.h"
#include "vbuddy.cpp"

#define MAX_SIM_CYC 2000000   // enough cycles for the full PDF build

//------------------------------------------------------------
// Copy gaussian.mem to data.hex so data memory loads it
//------------------------------------------------------------
void loadDataFile(const std::string &file) {
    std::string src = "tests/reference/" + file;
    std::string cmd = "cp " + src + " data.hex";
    std::ignore = system(cmd.c_str());
    std::cout << "Loaded data file: " << src << " → data.hex\n";
}


int main(int argc, char **argv) {

    Verilated::commandArgs(argc, argv);

    //--------------------------------------------------------
    // Instantiate CPU
    //--------------------------------------------------------
    Vtop *top = new Vtop;

    //--------------------------------------------------------
    // Enable waveform tracing
    //--------------------------------------------------------
    Verilated::traceEverOn(true);
    VerilatedVcdC *tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("pdf_vbuddy.vcd");

    //--------------------------------------------------------
    // Load gaussian.mem into data.hex for the CPU
    //--------------------------------------------------------
    loadDataFile("gaussian.mem");

    //--------------------------------------------------------
    // Open VBuddy
    //--------------------------------------------------------
    if (!vbdOpen()) {
        std::cerr << "ERROR: Could not connect to VBuddy.\n";
        return -1;
    }

    vbdHeader("PDF Display");
    vbdSetMode(1);
    vbdBar(0);

    std::cout << "VBuddy connected. Starting simulation...\n";

    //--------------------------------------------------------
    // Optional: LOG PDF values written during display stage
    //--------------------------------------------------------
    std::ofstream pdf_log("pdf_output.txt");

    //--------------------------------------------------------
    // Reset CPU
    //--------------------------------------------------------
    top->clk = 1;
    top->rst = 1;
    top->eval();
    top->rst = 0;

    //--------------------------------------------------------
    // MAIN SIMULATION LOOP
    //--------------------------------------------------------
    for (int cycle = 0; cycle < MAX_SIM_CYC; cycle++) {

        // Toggle clock twice per cycle
        for (int tick = 0; tick < 2; tick++) {
            top->clk = !top->clk;
            top->eval();
            tfp->dump(2 * cycle + tick);
        }

        //----------------------------------------------------
        // VBuddy live graph of a0
        //----------------------------------------------------
        vbdPlot(top->a0, 0, 255);
        vbdCycle(cycle);

        //----------------------------------------------------
        // Log PDF bins when display loop runs
        // Display loop writes sequential bins into a0
        //----------------------------------------------------
        if (true) { 
            pdf_log << top->a0 << "\n";
        }

        //----------------------------------------------------
        // Quit conditions
        //----------------------------------------------------
        if (vbdGetkey() == 'q' || Verilated::gotFinish())
            break;
    }

    pdf_log.close();
    vbdClose();
    tfp->close();

    std::cout << "Simulation complete. PDF written to pdf_output.txt\n";
    return 0;
}
