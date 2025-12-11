module instr_mem #(
    parameter INIT_FILE  = "../rtl/control_unit/program.hex" // very careful with this path here!!!
) (
    input  logic [31:0] A,     // PC address from the Program Counter
    output logic [31:0] RD     // 32-bit instruction output
);

    // 256-word x 32-bit words ROM
    logic [31:0] ROM [255:0];

    // Load the machine-code program into ROM
    initial begin
        $display("Loading the .mem program into instruction memory...");
        $readmemh(INIT_FILE, ROM); 

    end

    // Asynchronous read. If adress is gone past ROM size, print 0
    assign RD = (A[31:2] <= 255) ? ROM[A[31:2]] : 32'h0;


endmodule

