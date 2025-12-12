#pragma once
#include "base_testbench.h"

//recall byte adressing for a CPU RISCV.
//so if data mem goes from 32 bit words 0 to 1024, thats 0x1FFFF bytes of adressing
//hence to access a 32-bit word, use the address of its first byte (lowest memory address for that word) because memory is little-endian.
class DataMemTestbench : public BaseTestbench {
public:
    int expected_mem_index;
    int BASE_ADDRESS = 0x0001FFFF;
    std::vector<int>SampleAdresses;
    std::vector<int>Range;
    void initializeInputs() override {
        top->clk = 0;
        top->WE = 0;
        top->ALUResult = 0;
        top->WD = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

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

    // Reset helper
    void reset() {
        top->rst = 1;
        evaluate();     // asynchronous reset works instantly
        top->rst = 0;
    }



    void Read_Mem() {
        initializeInputs();
        SampleAdresses = {
            6, 10, 22, 27, 1024, 995, 853
        }
        
        expected_mem_index = (top->ALUResult)-BASE_ADDRESS;
        evaluate();
        EXPECT_EQ(top->RB, memory[mem_index]);
    }

    void Write_Operation() {
        initializeInputs();
        range.pushback(BASE_ADDRESS);
        range.pushback(BASE_ADDRESS+8);
        int A = range[0] + rand() % (range[1] - range[0] + 1);
        int mem_index = ( A - BASE_ADDRESS ) >> 2;
        top->ALUResult = A;
        top->WD = 0xDEADBEEF; //random number
        top->WE;
        clock();
        //extra logic needed to write to file etc
        EXPECT_EQ(mem[mem_index], top->WD);
    }

    void Read_after_Write(){
        initializeInputs();
        top->WE = 0;
        top->ALUResult = A;
        evaluate();
        EXPECT_EQ(top->RD, top->WD);
        //same value as written above. Read after write follows from write
    }

    void Multiple_Writes_Reads(){
        std::vector<int>SampleAdresses = {9, 45, 34, 100, 104, 999};
        std::vector<int>SampleValues = {0FEAC, 00300, 0004, 0FFFF0, 0EEE0, 555};
        initializeInputs();
        for (int i; i<SampleAdresses.size(); i++){
            top->WD = SampleValues[i];
            top->A = SampleAdresses[i];
            clock();
        }
        //logic to change mem file
        for (int i; i<SampleAdresses.size(); i++){
            int A = top->ALUResult
            clock();
            EXPECT_EQ(top->RD, SampleValues[i]);
        }
    }

    void Words_Alignment(){
        A = BASE_ADDRESS + 6;
        EXPECT_EQ(top->RD, mem[(A-BASE_ADDRESS)>>2]);
        top->ALUResult = BASE_ADDRESS + 6;
        top->WD = 

        initializeInputs();
        top->ALUop1 = 7;
        top->ALUop2 = 7;
        evaluate();
        EXPECT_EQ(top->EQ, 1);
        top->ALUop2 = 8;
        evaluate();
        EXPECT_EQ(top->EQ, 0);
    }
    
    void Out_of_Bounds_Read(){
        initializeInputs();
        top-> ALUctrl = 0b111;
        evaluate();
        EXPECT_EQ(top->ALUout, 0);
    }

    void Out_of_Bounds_Write(){
        initializeInputs();
        top-> ALUctrl = 0b111;
        evaluate();
        EXPECT_EQ(top->ALUout, 0);
    }
};


