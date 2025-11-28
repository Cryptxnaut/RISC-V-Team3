module instr_mem (
    input  logic [31:0] A,     // PC address from the Program Counter
    output logic [31:0] RD     // 32-bit instruction output
);

    // 256-word x 32-bit words ROM
    logic [31:0] ROM [0:255];

    // Load the machine-code program into ROM
    initial begin
        $display("Loading program.hex into instruction memory...");
        $readmemh("program.hex", ROM);
    end

    // Asynchronous read
    assign RD = ROM[A[31:2]];

endmodule
