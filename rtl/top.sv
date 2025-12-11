// Wrapper module for verification - instantiates the pipelined CPU
module top (
    input  logic        clk,
    input  logic        rst,
    input  logic        trigger,  // Not used, but required by testbench
    output logic [31:0] a0
);

    // Instantiate the pipelined CPU
    top_top #(
        .ADDRESS_WIDTH(32),
        .DATA_WIDTH(32)
    ) cpu (
        .clk(clk),
        .rst(rst),
        .a0(a0)
    );

endmodule
