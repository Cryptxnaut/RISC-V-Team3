#include "Vdut.h"
#include "verilated.h"
#include <iostream>

int main() {
    Vdut* top = new Vdut;
    
    // Reset
    top->clk = 0;
    top->rst = 1;
    top->eval();
    
    // Clock with reset
    for(int i = 0; i < 10; i++) {
        top->clk = 0;
        top->eval();
        top->clk = 1;
        top->eval();
    }
    
    // Release reset
    top->rst = 0;
    top->eval();
    
    // Run for many cycles
    for(int i = 0; i < 10000; i++) {
        top->clk = 0;
        top->eval();
        top->clk = 1;
        top->eval();
        
        if(i % 1000 == 0) {
            std::cout << "Cycle " << i << ": a0 = " << top->a0 << std::endl;
        }
    }
    
    std::cout << "Final a0 = " << top->a0 << std::endl;
    
    top->final();
    delete top;
    return 0;
}
