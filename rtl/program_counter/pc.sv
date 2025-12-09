module pc #(
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst,  // asynchronous reset
    input logic PCsrc,  //MUX entry
    input logic [DATA_WIDTH - 1:0] target,  //Final jump target
    output logic [DATA_WIDTH - 1:0] PC  //current program counter
);

    logic [DATA_WIDTH - 1:0] PCNext;
    logic [DATA_WIDTH - 1:0] branch_PC;

    always_comb begin
        if (PCsrc)
            PCNext = target; //jumps to final target
        else 
            PCNext = PC +4;
    end

    always_ff @(posedge clk or posedge rst) begin
    if (rst)
        PC <= {DATA_WIDTH{1'b0}};  //asynchronous reset
    else
        PC <= PCNext;
    end

endmodule
