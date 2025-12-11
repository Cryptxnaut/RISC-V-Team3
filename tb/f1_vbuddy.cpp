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

    vbdHeader("Single PDF");  // Changed from "PDF Display" to match your TEST_F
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
    // MAIN SIMULATION LOOP - Using your TEST_F logic
    //--------------------------------------------------------
    const int MAX_FUNC_CYC = 1000650;   // this gives pdf.s enough time to build the PDF
    int  bins = 0;     // display-cycle counter
    bool display = false;
    int  prev_a0 = top->a0; // value of a0 before display phase
    
    for (int i = 0; i < MAX_FUNC_CYC && !Verilated::gotFinish(); ++i) {

        // Toggle clock twice per cycle (your runSimulation(1) equivalent)
        for (int tick = 0; tick < 2; tick++) {
            top->clk = !top->clk;
            top->eval();
            tfp->dump(2 * i + tick);
        }

        // display turns on the first time the program changes a0
        if (!display && top->a0 != prev_a0) {
            prev_a0 = top->a0;
            display = true;
        }

        if (display) {
            ++bins;

            // a0 only changes every 4 instructions in display loop
            // so that we can fit the shape in a single or less windows
            if (bins % 4 == 0) {
                vbdCycle(i);
                vbdPlot(int(top->a0) & 0xFF, 0, 255);
            }
        }

        // Log to file (optional)
        pdf_log << top->a0 << "\n";

        // Quit condition (optional - kept from original)
        if (vbdGetkey() == 'q')
            break;
    }

    pdf_log.close();
    vbdClose();
    tfp->close();

    std::cout << "Simulation complete. PDF written to pdf_output.txt\n";
    return 0;
}