module pc #(
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,  // asynchronous reset
    input logic PCsrc,  //MUX entry
    input logic [DATA_WIDTH - 1:0] ImmExt,  //externally computed immediate
    output logic [DATA_WIDTH - 1:0] PC  //current program counter
);

    logic [DATA_WIDTH - 1:0] PCNext;
    logic [DATA_WIDTH - 1:0] branch_PC;
    logic [DATA_WIDTH - 1:0] inc_pc;

//PC + ImmExt
assign branch_PC = PC + ImmExt;

//PC + 4
assign inc_pc = PC + 32'd4;

//MUX selection
assign PCNext = PCsrc ? branch_PC : inc_pc;

//PC Register
always_ff @(posedge clk or posedge rst) begin
    if (rst)
        PC <= {DATA_WIDTH{1'b0}};  //asynchronous reset
    else
        PC <= PCNext;
end

endmodule
