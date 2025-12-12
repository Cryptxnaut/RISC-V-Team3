#include <iostream>
#include <iomanip>
#include <cstdlib>
#include <fstream>

#include "verilated.h"
#include "verilated_vcd_c.h"
#include "Vtop.h"
#include "vbuddy.cpp"

#define MAX_SIM_CYC 200000

int main(int argc, char **argv, char **env)
{
    int simcyc;  
    int tick;    

    Verilated::commandArgs(argc, argv);
    
    Vtop *top = new Vtop;

    Verilated::traceEverOn(true);
    VerilatedVcdC *tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("f1_vbuddy.vcd");

    if (vbdOpen() != 1) return -1;
    vbdHeader("F1 Lights");
    vbdSetMode(0);   // LED bar graph mode

    // Initialize
    top->clk = 1;
    top->rst = 1;
    top->trigger = 1;

    // Simulation loop
    for (simcyc = 0; simcyc < MAX_SIM_CYC; simcyc++) {

        // clock toggles
        for (tick = 0; tick < 2; tick++) {
            tfp->dump(2 * simcyc + tick);
            top->clk = !top->clk;
            top->eval();
        }

        // release reset after a few cycles
        top->rst = (simcyc < 5);

        // LED bar = current CPU output
        int lights = top->a0 & 0xFF;   // keep 8-bit LED
        vbdBar(lights);

        vbdCycle(simcyc);

        if (Verilated::gotFinish() || vbdGetkey() == 'q')
            break;
    }

    vbdClose();
    tfp->close();
    exit(0);
}
