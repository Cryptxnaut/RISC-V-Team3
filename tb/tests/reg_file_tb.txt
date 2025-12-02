#include "reg_file_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
-Correct register file operation
-Only updates on a clock posedge. 
-A1, A2, A3 are reading adresses
-WD3 is ..
-RD1 is out

So 3 read 2 write port Register File?
*/

TEST_F(RegFileTestbench, Writetox1){
    Writetox1();
}

TEST_F(RegFileTestbench, AttemptWritetox0){
    AttemptWritetox0();
}

TEST_F(RegFileTestbench, ReadingMultipleAdresses){
    ReadingMultipleAddresses();
}

TEST_F(RegFileTestbench, Writetox10checka0){
    Writetox10Checka0();
}







