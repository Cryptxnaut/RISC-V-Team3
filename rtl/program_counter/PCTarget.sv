module PCTarget #(
    DATA_WIDTH = 32
) (
    input logic [DATA_WIDTH - 1:0] SignImm,
    input logic [DATA_WIDTH - 1:0] PCPlus4,
    output logic [DATA_WIDTH - 1:0] PCBranch
);
    always_comb begin
        PCBranch = PCPlus4 + (SignImm << 1);
    end

endmodule
