#pragma once
#include "base_testbench.h"

class AluTopTestbench : public BaseTestbench {
public:


    std::vector<uint32_t> registers;

    // Load "program.mem" into ROM array
    InstrMemTestbench() {
        std::ifstream infile("../rtl/alu/reg_file.mem");  //careful w the path here!!!
        std::string line;
        while (std::getline(infile, line)) {
            if (line.empty()) continue;
            uint32_t val = std::stoul(line, nullptr, 16);
            //std::cout << std::hex << val << std::endl; // optional, print in hex
            registers.push_back(val);
        }
        // go up to 260 entries for failsafe of out of bound, which should NEVER happen.
        while (registers.size() < 260)
            registers.push_back(0);
    }

    void initializeInputs() override {
        top->clk = 0;
        top->RegWrite = 0;
        top->ALUsrc = 0;
        top->rs1 = 0;
        top->rs2 = 0;
        top->rd = 0;
        top->ImmOp = 0;
        top->ALuctrl = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }


        // Clock simulator - generates one clock cycle, analyzes PGT
    void clock() {
        // falling edge
        top->clk = 0;
        evaluate();

        // rising edge
        top->clk = 1;
        evaluate();
    }   


    // Multiple clock cycles
    void simcycles(int n) {
        for (int i = 0; i < n; i++) {
            clock();
        }
    }


    void WriteToRegReadBack() {
        initializeInputs();
        top->rd1 = 1;
        top->RegWrite = 1;
        top-> ALUsrc = 1;
        top->rs1 = 1;
        top->rs2 = 1;
        top-> ALUctrl = ADD;
        top->ImmOp = 42;
        clock();
        EXPECT_EQ(top->ALUout, 42);
        EXPECT_EQ(top->registers[1], 42);
    }

    void ALUSourceMux() {
        initializeInputs();
        top->rs2 = 2;
        top->ImmOp = 0b100;
        top-> ALUsrc = 0;
        EXPECT_EQ(top->ALUop2, register[2]);
        top->ALUsrc = 1;
        EXPECT_EQ(top->ALUop2, 0b100);
    }

    void ALUOperations(){
        initializeInputs();
        top->ALUop1 = 6;
        top->ALUOp2 = 54;

        top->ALUctrl = ADD;
        clock();
        EXPECT_EQ(top->ALUout, 60);

        top->ALUctrl = SUB;
        clock();
        EXPECT_EQ(top->ALUout, 48);

        top->ALUctrl = AND;
        clock();
        EXPECT_EQ(top->ALUout, 0);
        
        top->ALUctrl = OR;
        clock();
        EXPECT_EQ(top->ALUout, 0);

        top->ALUop1 = 54;
        top->ALUOp2 = 54;
        clock();
        EXPECT_EQ(top->EQ, 1);
    }

    void WritetoMultipleRegsRead(){

        //write values to reg 1,2

        initializeInputs();

        EXPECT_EQ(top->ALUout, 48);
        EXPECT_EQ(top->EQ, 1);
        //correct reg file update
        
    }
};


