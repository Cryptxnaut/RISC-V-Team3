/*
 *  Verifies the results of the extender, exits with a 0 on success.
 */

#include "extend_tb.h"

Vdut *top;
VerilatedVcdC *tfp;
unsigned int ticks = 0;

class extendTestbench : public BaseTestbench
{
protected:
    void initializeInputs() override
    {
        top->sel = 0;
        top->in0 = 0;
        top->in1 = 0;
        // output: out
    }
};

TEST_F(ExtendTestbench, ExtendItypeWorksTest)
{
    top->imm_src = 3'b0;
    top->imm_op = 1;
    top-> imm_ext = 0;
//CONT
    top->eval();

    EXPECT_EQ(top->out, 1);
}

TEST_F(MuxTestbench, Mux1WorksTest)
{
    top->sel = 1;
    top->in0 = 0;
    top->in1 = 1;

    top->eval();

    EXPECT_EQ(top->out, 1);
}

int main(int argc, char **argv)
{
    top = new Vdut;
    tfp = new VerilatedVcdC;

    Verilated::traceEverOn(true);
    top->trace(tfp, 99);
    tfp->open("waveform.vcd");

    testing::InitGoogleTest(&argc, argv);
    auto res = RUN_ALL_TESTS();

    top->final();
    tfp->close();

    delete top;
    delete tfp;

    return res;
}
