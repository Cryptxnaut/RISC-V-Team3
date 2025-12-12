#include <iostream>
#include <fstream>
#include <string>

#include "verilated.h"
#include "verilated_vcd_c.h"
#include "Vtop.h"
#include "vbuddy.cpp"

#define MAX_SIM_CYC 2000000   // enough cycles for the full PDF build

void loadDataFile(const std::string &file) {
    std::string cmd = "cp " + file + " data.hex";
    std::ignore = system(cmd.c_str());
}


int main(int argc, char **argv) {

    Verilated::commandArgs(argc, argv);
    Vtop *top = new Vtop;

    Verilated::traceEverOn(true);
    VerilatedVcdC *tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("pdf_vbuddy.vcd");

    loadDataFile("data.hex");   // <-- now we load whatever run_pdf.sh selects

    if (!vbdOpen()) {
        std::cerr << "ERROR: Could not connect to VBuddy.\n";
        return -1;
    }

    vbdHeader("Single PDF"); 
    vbdSetMode(1);
    vbdBar(0);

    std::cout << "VBuddy connected. Starting simulation...\n";

    std::ofstream pdf_log("pdf_output.txt");
    top->clk = 1;
    top->rst = 1;
    top->eval();
    top->rst = 0;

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

        pdf_log << top->a0 << "\n";

        if (vbdGetkey() == 'q')
            break;
    }

    pdf_log.close();
    vbdClose();
    tfp->close();

    std::cout << "Simulation complete. PDF written to pdf_output.txt\n";
    return 0;
}