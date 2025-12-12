#pragma once
#include "base_testbench.h"
#include <fstream>
#include <sstream>
#include <vector>
#include <iomanip>
#include <iostream>

class InstrMemTestbench : public BaseTestbench {
public:

    

    std::vector<uint32_t> ROM;

    // Load "program.mem" into ROM array
    InstrMemTestbench() {
        std::ifstream infile("../rtl/control_unit/program.mem");  //careful w the path here!!!
        std::string line;
        while (std::getline(infile, line)) {
            if (line.empty()) continue;
            uint32_t val = std::stoul(line, nullptr, 16);
            //std::cout << std::hex << val << std::endl; // optional, print in hex
            ROM.push_back(val);
        }
        // go up to 260 entries for failsafe of out of bound, which should NEVER happen.
        while (ROM.size() < 260)
            ROM.push_back(0);
    }

    void initializeInputs() override {
        top->A=0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }
    
    void ROM_FirstInstruction() {
        initializeInputs();
        evaluate();
        EXPECT_EQ(top->RD, ROM[0]);
    }

    void ROM_SecondInstruction() {
        initializeInputs();
        top->A=4;
        evaluate();
        EXPECT_EQ(top->RD, ROM[1]);
    }

    void ROM_MiddleInstruction(){
        initializeInputs();
        top->A=100*4;
        evaluate();
        EXPECT_EQ(top->RD, ROM[100]);

    }

    void ROM_LastInstruction(){
        initializeInputs();
        top->A=254*4;
        evaluate();
        EXPECT_EQ(top->RD, ROM[254]);

    }

    void ROM_OutOfBounds(){
        initializeInputs();
        top->A=258*4;
        evaluate();
        EXPECT_EQ(top->RD, ROM[258]);
    }

};


