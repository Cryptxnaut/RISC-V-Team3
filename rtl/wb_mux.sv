module wb_mux (
    input  logic [1:0] ResultSrc,   // 00 = ALU, 01 = DMEM, 10 = PC+4
    input  logic [31:0] ALUout,
    input  logic [31:0] LoadData,
    input  logic [31:0] PC_plus_4,

    output logic [31:0] WriteBackData
);

    always_comb begin
        unique case (ResultSrc)
            2'b00: WriteBackData = ALUout;      // ALU result
            2'b01: WriteBackData = LoadData;    // load from memory
            2'b10: WriteBackData = PC_plus_4;   // jal, jalr
            default: WriteBackData = ALUout;
        endcase
    end

endmodule
