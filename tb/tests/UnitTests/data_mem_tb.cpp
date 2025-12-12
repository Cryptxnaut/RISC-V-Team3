#include "data_mem_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
-Correct adding
-Correct substracting
-Correct bitwise and
-Correct bitwise or
-Correct Comparison
-Default failsafe
*/

TEST_F(DataMemTestbench, ALU_Addition){
    ALU_Addition();
}

TEST_F(AluTestbench, ALU_Substraction){
    ALU_Substraction();
}

TEST_F(AluTestbench, ALU_ANDOROperations){
    ALU_ANDOROperations();
}

TEST_F(AluTestbench, ALU_Comparison){
    ALU_Comparison();
}

TEST_F(AluTestbench, ALU_EQFlag){
    ALU_EQFlag();
}

TEST_F(AluTestbench, ALU_Default){
    ALU_Default();
}







