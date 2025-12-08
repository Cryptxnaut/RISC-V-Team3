module pc_target #(
    parameter DATA_WIDTH = 32
) (
    input logic [DATA_WIDTH - 1:0] SignImm,
    input logic [DATA_WIDTH - 1:0] PC,
    output logic [DATA_WIDTH - 1:0] PCTarget
);
    always_comb begin
        PCTarget = PC + SignImm;
    end

endmodule
