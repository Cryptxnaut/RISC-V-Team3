#include "data_cache_testbench.h"
#include <iostream>

unsigned int ticks = 0;

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    
    DataCacheTestbench tb;
    tb.SetUp();
    
    std::cout << "=== Simple Write-Read Test ===" << std::endl;
    
    // Reset
    tb.reset();
    std::cout << "After reset:" << std::endl;
    std::cout << "  cpu_ready = " << (int)tb.top->cpu_ready << std::endl;
    std::cout << "  cpu_hit = " << (int)tb.top->cpu_hit << std::endl;
    
    // Write to address 0x1000 with data 0xAABBCCDD
    std::cout << "\nWriting 0xAABBCCDD to address 0x1000..." << std::endl;
    tb.top->cpu_valid = 1;
    tb.top->cpu_addr = 0x1000;
    tb.top->cpu_wdata = 0xAABBCCDD;
    tb.top->cpu_byte_en = 0xF;
    tb.top->cpu_we = 1;
    tb.top->cpu_re = 0;
    
    // Clock and observe
    for (int i = 0; i < 20; i++) {
        tb.clock();
        std::cout << "Cycle " << i << ": cpu_ready=" << (int)tb.top->cpu_ready 
                  << " cpu_hit=" << (int)tb.top->cpu_hit
                  << " mem_req=" << (int)tb.top->mem_req
                  << " mem_we=" << (int)tb.top->mem_we << std::endl;
        if (tb.top->cpu_ready) {
            std::cout << "  Cache became ready!" << std::endl;
            break;
        }
    }
    
    // Deassert cpu_valid
    tb.top->cpu_valid = 0;
    tb.top->cpu_we = 0;
    tb.clock();
    
    // Read back
    std::cout << "\nReading from address 0x1000..." << std::endl;
    tb.top->cpu_valid = 1;
    tb.top->cpu_addr = 0x1000;
    tb.top->cpu_we = 0;
    tb.top->cpu_re = 1;
    
    for (int i = 0; i < 20; i++) {
        tb.clock();
        std::cout << "Cycle " << i << ": cpu_ready=" << (int)tb.top->cpu_ready 
                  << " cpu_hit=" << (int)tb.top->cpu_hit
                  << " cpu_rdata=0x" << std::hex << tb.top->cpu_rdata << std::dec << std::endl;
        if (tb.top->cpu_ready) {
            std::cout << "  Cache became ready!" << std::endl;
            std::cout << "  Final rdata = 0x" << std::hex << tb.top->cpu_rdata << std::dec << std::endl;
            break;
        }
    }
    
    tb.TearDown();
    return 0;
}
