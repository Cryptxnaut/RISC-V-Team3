module FwdA_mux #(
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD1E,          // register data 1
    input logic [DATA_WIDTH-1:0] ResultW,       // writeback stage result
    input logic [DATA_WIDTH-1:0] ALUResultM,    // memory stage ALU result
    input logic [1:0] ForwardAE,                // 2bit control from hazard unit
    output logic [DATA_WIDTH-1:0] SrcAE
);
    always_comb begin
        case(ForwardAE)
            2'b00: SrcAE = RD1E;          // no forwarding
            2'b01: SrcAE = ResultW;       // forward from writeback stage
            2'b10: SrcAE = ALUResultM;    // forward from memory stage
            default: SrcAE = '0;
        endcase
    end

endmodule
