module pc #(
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,  // asynchronous reset
    input logic en,
    input logic PCsrc,  //MUX entry
    input logic [DATA_WIDTH - 1:0] PCBranch,  //externally computed immediate
    output logic [DATA_WIDTH - 1:0] PCPlus4,  //program counter increment
    output logic [DATA_WIDTH - 1:0] PC  //current program counter
);

    logic [DATA_WIDTH - 1:0] PCNext;
    logic [DATA_WIDTH - 1:0] inc_pc;

//PC + 4
assign PCPlus4 = PC + 32'd4;

//MUX selection
assign PCNext = PCsrc ? PCBranch : PCPlus4;

//PC Register
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        PC <= {DATA_WIDTH{1'b0}};  //asynchronous reset
    end
    else if (en) begin
        PC <= PCNext;
    end
end

endmodule
