#include "data_mem_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
-Correct read
-Correct write
-Correct read after write
-Correct multiple writes and reads
-Correct word alignment
-Correct out of bounds write and read behaviour
*/

TEST_F(DataMemTestbench, Read_Mem){
    Read_Mem();
}

TEST_F(DataMemTestbench, Write_Operation){
    Write_Operation();
}

TEST_F(DataMemTestbench, Read_after_Write){
    Read_after_Write();
}

TEST_F(DataMemTestbench, Multiple_Writes_Reads){
    Multiple_Writes_Reads();
}

TEST_F(DataMemTestbench, Words_Alignment){
    Words_Alignment();
}

TEST_F(DataMemTestbench, Out_of_Bounds_Read){
    Out_of_Bounds_Read();
}

TEST_F(DataMemTestbench, Out_of_Bounds_Write){
    Out_of_Bounds_Write();
}