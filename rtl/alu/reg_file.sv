module reg_file #(
    parameter ADDRESS_WIDTH = 5,
    parameter DATA_WIDTH = 32
)(
    input logic clk,
    input logic rst,                            // reset signal to prevent writes during reset
    input logic WE3,                            // write enable    
    input logic [ADDRESS_WIDTH-1:0] AD1,        // read address 1
    input logic [ADDRESS_WIDTH-1:0] AD2,        // read address 2
    input logic [ADDRESS_WIDTH-1:0] AD3,        // write address
    input logic [DATA_WIDTH-1:0] WD3,           // write data
    
    output logic [DATA_WIDTH-1:0] RD1,          // read data 1
    output logic [DATA_WIDTH-1:0] RD2,          // read data 2
    // for debugging purposes
    output logic [DATA_WIDTH-1:0] a0,           // reg x10
    output logic [DATA_WIDTH-1:0] a1,           // reg x11
    output logic [DATA_WIDTH-1:0] t1            // reg x6
);

    logic [DATA_WIDTH-1:0] regFile [2**ADDRESS_WIDTH-1:0];

    //load initial contents of register file from mem file
    initial begin
        $display("Loading reg_file.mem into regfile ...");
        $readmemh("../rtl/alu/reg_file.mem", regFile);
    end

    always_ff @(negedge clk) begin // write on neg edge
        if (!rst && (WE3 && (AD3 != 0))) begin //prevents writing during reset and to x0
            regFile[AD3] <= WD3;
            // Debug ra writes for TestJalRet
            if (AD3 == 1)
                $display("[REGFILE] x1 (ra) <= %h", WD3);
        end
    end

    // read register values
    always_comb begin        
        RD1 = regFile[AD1];
        RD2 = regFile[AD2];

        // debug outputs
        a0 = regFile[10];
        a1 = regFile[11];
        t1 = regFile[6];
    end
    
    // Debug register reads
    always @(*) begin
        if (AD2 == 7 && RD2 != 32'hxxxxxxxx) begin
            $display("[REGFILE] Reading t2 (x7): value=0x%h", RD2); //debug read of t2
        end
    end

endmodule
