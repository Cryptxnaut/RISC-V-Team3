module pc #(
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,  // asynchronous reset
    input logic PCSrc,  //MUX entry
    input logic [DATA_WIDTH - 1:0] ImmOp,  //externally computed immediate
    output logic [DATA_WIDTH - 1:0] PC  //current program counter
);

    logic [DATA_WIDTH - 1:0] next_PC;
    logic [DATA_WIDTH - 1:0] branch_PC;
    logic [DATA_WIDTH - 1:0] inc_pc;

//PC + ImmOp
assign branch_PC = PC + ImmOp;

//PC + 4
assign inc_PC = PC + 32'd4;

//MUX selection
assign next_PC = PCSrc ? branch_PC : inc_PC;

//PC Register
always_ff @(posedge clk or posedge rst) begin
    if (rst)
        PC <= {DATA_WIDTH{1'b0}};  //asynchronous reset
    else
        PC <= next_PC;
end

endmodule
