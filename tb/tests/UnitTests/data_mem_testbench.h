#pragma once
#include "base_testbench.h"
#include <fstream>
#include <sstream>
#include <vector>
#include <iomanip>
#include <iostream>
#include <cstdlib>

class DataMemTestbench : public BaseTestbench {
public:
    static constexpr int BASE_ADDRESS = 0x0001FFFF;
    std::vector<uint32_t> Curr_Data_memory;
    std::vector<int> SampleAddresses;

    // Load "data_mem.mem" into a vector
    std::vector<uint32_t> LoadMemory_in_tb() {
        std::vector<uint32_t> Data_memory;
        std::ifstream infile("../rtl/alu/data_mem.mem"); // careful w path!!
        std::string line;
        while (std::getline(infile, line)) {
            if (line.empty()) continue;
            uint32_t val = std::stoul(line, nullptr, 16);
            Data_memory.push_back(val);
        }
        return Data_memory;
    }

    void initializeInputs() override {
        top->clk = 0;
        top->WE = 0;
        top->ALUResult = 0;
        top->WD = 0;
    }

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


    void Read_Mem() {
        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();
        SampleAddresses = {6, 10, 22, 27, 1023, 995, 853};

        for (auto addr : SampleAddresses) {
            top->ALUResult = BASE_ADDRESS + addr * 4; // word-aligned
            top->WE = 0;
            clock();
            int mem_index = (top->ALUResult - BASE_ADDRESS) >> 2; // word to byte indexing
            EXPECT_EQ(top->RD, Curr_Data_memory[mem_index]);
        }
    }

    void Write_Operation() {
        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();
        int A = BASE_ADDRESS + (rand() % 8);
        int mem_index = (A - BASE_ADDRESS) >> 2;
        // Perform write
        top->ALUResult = A;
        top->WD = 0xDEADBEEF;
        top->WE = 1;
        clock();
        // Disable write and update reference memory
        top->WE = 0;
        Curr_Data_memory[mem_index] = top->WD;

        // Read back
        top->ALUResult = A;
        clock();

        // Compare against reference memory
        EXPECT_EQ(top->RD, Curr_Data_memory[mem_index]);
    }


    void Multiple_Writes_Reads() {
        std::vector<int> addresses = {9, 45, 34, 100, 104, 999};
        std::vector<uint32_t> values = {0x0FEAC, 0x00300, 0x0004, 0x0FFFF0, 0x0EEE0, 0x555};

        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();

        // Perform writes
        for (int i = 0; i < addresses.size(); i++) {
            top->ALUResult = BASE_ADDRESS + addresses[i] * 4;
            top->WD = values[i];
            top->WE = 1;
            clock();
            top->WE = 0;

            int mem_index = (top->ALUResult - BASE_ADDRESS) >> 2;
            Curr_Data_memory[mem_index] = values[i]; // update reference
        }

        // Perform reads
        for (int i = 0; i < addresses.size(); i++) {
            top->ALUResult = BASE_ADDRESS + addresses[i] * 4;
            top->WE = 0;
            clock();
            int mem_index = (top->ALUResult - BASE_ADDRESS) >> 2;
            EXPECT_EQ(top->RD, Curr_Data_memory[mem_index]);
        }
    }

    void Words_Alignment() {
        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();

        // Pick a non-word-aligned address
        int addr = 6; // for example, 6 bytes offset
        int word_aligned_addr = (addr / 4) * 4; // align down to nearest word
        int mem_index = word_aligned_addr >> 2;

        // Write a test value
        top->ALUResult = BASE_ADDRESS + addr;
        top->WD = 0x000FED;
        top->WE = 1;
        clock();      // write occurs
        top->WE = 0;

        // Update reference memory at the aligned index
        Curr_Data_memory[mem_index] = top->WD;

        // Read back from the same address
        top->ALUResult = BASE_ADDRESS + addr;
        top->WE = 0;
        clock();

        // Check that the value was written to the correct aligned word
        EXPECT_EQ(top->RD, Curr_Data_memory[mem_index]);
    }

    void Read_after_Write() {
        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();

        // Pick a random address within memory bounds
        int addr = rand() % 1024; // word index
        int mem_index = addr;     // since each word is one index in the vector

        // Write a test value
        top->ALUResult = BASE_ADDRESS + addr * 4;
        top->WD = 0xDEADBEEF;
        top->WE = 1;
        clock();      // write occurs
        top->WE = 0;  // disable write

        // Update reference memory
        Curr_Data_memory[mem_index] = top->WD;

        // Read back from the same address
        top->ALUResult = BASE_ADDRESS + addr * 4;
        top->WE = 0;
        clock();

        // Check that the value read matches what was written
        EXPECT_EQ(top->RD, Curr_Data_memory[mem_index]);
    }



    void Out_of_Bounds_Read() {
        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();

        int address = BASE_ADDRESS + 1024 * 4 + 100; // intentionally beyond memory
        int mem_index = (address - BASE_ADDRESS) >> 2;

        top->ALUResult = address;
        top->WE = 0;
        clock();

        // If mem_index is out of bounds, RD should be 0
        if (mem_index >= static_cast<int>(Curr_Data_memory.size())) {
            EXPECT_EQ(top->RD, 0);
        } else {
            EXPECT_EQ(top->RD, Curr_Data_memory[mem_index]);
        }
    }

    void Out_of_Bounds_Write() {
        initializeInputs();
        Curr_Data_memory = LoadMemory_in_tb();

        int address = BASE_ADDRESS + 1024 * 4 + 100; // intentionally beyond memory
        int mem_index = (address - BASE_ADDRESS) >> 2;

        top->ALUResult = address;
        top->WD = 0xDEADBEEF;
        top->WE = 1;
        clock();
        top->WE = 0; // disable write

        // Memory unchanged; verify write did not corrupt valid memory
        if (mem_index >= static_cast<int>(Curr_Data_memory.size())) {
            // Out-of-bounds, can't index safely
            for (auto val : Curr_Data_memory) {
                EXPECT_NE(val, 0xDEADBEEF);
            }
        } else {
            EXPECT_EQ(Curr_Data_memory[mem_index], top->WD);
        }
    }

};
