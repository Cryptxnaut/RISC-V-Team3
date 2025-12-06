module res_mux #(
    parameter ADDRESS_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] ReadDataW,            // ReadData from data memory
    input logic [DATA_WIDTH-1:0] ALUResultW,     // ALU result
    input logic [DATA_WIDTH-1:0] PCPlus4W,       // PC + 4
    input logic [1:0] ResultSrcW,                   // ALU source select 2bits
    output logic [DATA_WIDTH-1:0] ResultW
);
    always_comb begin
        case(ResultSrcW)
            2'b00: ResultW = ALUResultW;      // typical ALU result
            2'b01: ResultW = ReadDataW;             // load result from data memory
            2'b10: ResultW = PCPlus4W;        // link (jal, jalr) instruction
            default: ResultW = '0;
        endcase
    end

endmodule
