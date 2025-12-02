module instr_mem (
    input  logic [31:0] A,     // PC address from the Program Counter
    output logic [31:0] RD     // 32-bit instruction output
);

    // 256-word x 32-bit words ROM
    logic [31:0] ROM [255:0];

    // Load the machine-code program into ROM
    initial begin
        $display("Loading program.hex into instruction memory...");
        $readmemh("../rtl/control_unit/program.mem", ROM); // very careful with this path here!!!

    end

    // Asynchronous read. If adress is gone past ROM size, print 0
    assign RD = (A[31:2] <= 255) ? ROM[A[31:2]] : 32'h0;


endmodule

