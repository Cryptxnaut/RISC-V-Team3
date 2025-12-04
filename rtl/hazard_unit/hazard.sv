module hazard #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 32,
    parameter WRITE_WIDTH = 5
)(
    input logic [WRITE_WIDTH-1:0] Rs1E,
    input logic [WRITE_WIDTH-1:0] Rs2E,

    output logic [1:0] ForwardAE,
    output logic [1:0] ForwardBE
);

    // ForwardA
    always_comb begin
        if(((Rs1E == RdM) && RegWriteM) && (Rs1E != 0)) begin
            ForwardAE = 2'b10;
        end
        else if(((Rs1E == RdW) && RegWriteW) && (Rs1E != 0)) begin
            ForwardAE = 2'b01;
        end
        else begin
            ForwardAE = 2'b00;
        end
    end

    // ForwardB
    always_comb begin
        if(((Rs2E == RdM) && RegWriteM) && (Rs2E != 0)) begin
            ForwardBE = 2'b10;
        end
        else if(((Rs2E == RdW) && RegWriteW) && (Rs2E != 0)) begin
            ForwardBE = 2'b01;
        end
        else begin
            ForwardBE = 2'b00;
        end
    end
endmodule
