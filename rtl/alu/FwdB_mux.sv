module FwdB_mux #(
    parameter DATA_WIDTH = 32
)(
    input logic [DATA_WIDTH-1:0] RD2E,          // register data 2
    input logic [DATA_WIDTH-1:0] ResultW,       // writeback stage result
    input logic [DATA_WIDTH-1:0] ALUResultM,    // memory stage ALU result
    input logic [1:0] ForwardBE,                // 2bit control from hazard unit
    output logic [DATA_WIDTH-1:0] WriteDataE
);

    always_comb begin
        case(ForwardBE)
            2'b00: WriteDataE = RD2E;          // no forwarding
            2'b01: WriteDataE = ResultW;       // forward from writeback stage
            2'b10: WriteDataE = ALUResultM;    // forward from memory stage
            default: WriteDataE = '0;
        endcase
    end
endmodule
