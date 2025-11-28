#include <verilated.h>
#include "Vsign_extend.h"
#include <iostream>
#include <iomanip>

void test_case(Vsign_extend* dut, uint32_t instr, uint8_t ImmSrc) {
    dut->instr = instr;
    dut->ImmSrc = ImmSrc;

    dut->eval();

    std::cout << "ImmSrc=" << std::hex << (int)ImmSrc
              << "  instr=0x" << std::setw(8) << std::setfill('0') << instr
              << "  ImmOp=0x" << std::setw(8) << std::setfill('0') << dut->ImmOp
              << std::endl;
}

int main(int argc, char** argv) {
    
    Verilated::commandArgs(argc, argv);
    Vsign_extend* dut = new Vsign_extend;

    std::cout << "---- SIGN EXTEND TESTBENCH ----" << std::endl;

    // Eg I-type
    test_case(dut, 0xFFF10113, 0);

    // Eg S-type
    test_case(dut, 0xFEA12023, 1);

    // Eg B-type
    test_case(dut, 0x01010663, 2);
 
    delete dut;
    return 0;
}
