module top_decode #(
    parameter DATA_WIDTH   = 32,
    parameter ADDRESS_WIDTH   = 32,
    parameter REG_ADDR_W   = 5
)(
    input  logic                     clk,
    input  logic                     FlushE,
    input  logic                     StallD,  //stall signal from hazard unit
    input  logic                     StallE,  //stall Execute during cache operations

    input  logic [ADDRESS_WIDTH-1:0]    InstrD, //fixed typo in bit length
    input  logic [DATA_WIDTH-1:0]    PCD,
    input  logic [DATA_WIDTH-1:0]    PCPlus4D,
    input  logic                     predict_taken_D,

    // Writeback stage inputs to register file
    input  logic                     RegWriteW,
    input  logic [REG_ADDR_W-1:0]    RdW,
    input  logic [DATA_WIDTH-1:0]    ResultW,

    // Outputs to hazard unit
    output logic [REG_ADDR_W-1:0]    Rs1D,
    output logic [REG_ADDR_W-1:0]    Rs2D,
    output logic [REG_ADDR_W-1:0]    RdD,
    output logic                     ResultSrcD_isLoad,  //don't think this is needed?

    // Outputs to Execute stage
    output logic [REG_ADDR_W-1:0]    Rs1E,
    output logic [REG_ADDR_W-1:0]    Rs2E,
    output logic [DATA_WIDTH-1:0]    RD1E,
    output logic [DATA_WIDTH-1:0]    RD2E,
    output logic [DATA_WIDTH-1:0]    PCE,
    output logic [REG_ADDR_W-1:0]    RdE,
    output logic [DATA_WIDTH-1:0]    ImmExtE,
    output logic [DATA_WIDTH-1:0]    PCPlus4E,

    output logic                     RegWriteE,
    output logic [1:0]               ResultSrcE, //changed bit length
    output logic                     MemWriteE,
    output logic                     JumpE,
    output logic                     BranchE,
    output logic                     BranchIsNE_E, //needed for beq vs bne
    output logic                     BranchD, //branch in decode stage for hazard detection
    output logic                     JumpD,   //jump in decode stage for hazard detection
    output logic [2:0]               ALUControlE,
    output logic                     ALUSrcE,
    output logic [3:0]               ByteEnE, //added
    output logic                     predict_taken_E,
    output logic [DATA_WIDTH-1:0] a0
);

    assign Rs1D = InstrD[19:15];
    assign Rs2D = InstrD[24:20];
    assign RdD  = InstrD[11:7];

    // Control signals
    logic        RegWriteD;
    logic        ALUSrcD;
    logic [1:0]  ImmSrcD;
    logic [2:0]  ALUControlD;
    logic [1:0]  ResultSrcD_full;
    logic        MemWriteD;
    // BranchD and JumpD are output signals (declared in module ports)
    logic        BranchIsNE_D; // 1 = BNE, 0 = BEQ
    
    logic [3:0]  ByteEnD; //

    // Data path signals
    logic [DATA_WIDTH-1:0] RD1D;
    logic [DATA_WIDTH-1:0] RD2D;
    logic [DATA_WIDTH-1:0] ImmExtD;

    // Single-bit flag for hazard
    assign ResultSrcD_isLoad = ResultSrcD_full[0];  //don't think this is needed?

    cu_pipeline CU_D (
        .opcode    (InstrD[6:0]),
        .funct3    (InstrD[14:12]),
        .funct7    (InstrD[31:25]),

        .RegWrite  (RegWriteD),
        .ALUSrc    (ALUSrcD),
        .ImmSrc    (ImmSrcD),
        .ALUctrl   (ALUControlD),
        .ResultSrc (ResultSrcD_full),
        .MemWrite  (MemWriteD),
        .Branch    (BranchD),
        .BranchIsNE(BranchIsNE_D), 
        .Jump      (JumpD),
        .Jalr      (),  // Unused in this design
        .ALUOp1Src ()   // Unused in this design
    );

    reg_file #(
        .ADDRESS_WIDTH (REG_ADDR_W),
        .DATA_WIDTH    (DATA_WIDTH)
    ) RF (
        .clk  (clk),
        .rst  (rst),
        .WE3  (RegWriteW),
        .AD1  (Rs1D),
        .AD2  (Rs2D),
        .AD3  (RdW),
        .WD3  (ResultW),

        .RD1  (RD1D),
        .RD2  (RD2D),
        .a0   (a0),
        .a1   (),
        .t1   ()
    );

    sign_extend EXT (
        .instr  (InstrD),
        .ImmSrc (ImmSrcD),
        .ImmOp  (ImmExtD)
    );
    
    // Generate ByteEn from funct3 for load/store instructions
    // funct3[1:0] determines size: 00=byte, 01=halfword, 10=word
    always_comb begin
        case(InstrD[14:12])  // funct3
            3'b000: ByteEnD = 4'b0001;  // LB/SB - byte
            3'b001: ByteEnD = 4'b0011;  // LH/SH - halfword
            3'b010: ByteEnD = 4'b1111;  // LW/SW - word
            3'b100: ByteEnD = 4'b0001;  // LBU - byte unsigned
            3'b101: ByteEnD = 4'b0011;  // LHU - halfword unsigned
            default: ByteEnD = 4'b1111; // Default to word
        endcase
    end
    
    D_E #(
        .ADDRESS_WIDTH (ADDRESS_WIDTH),
        .DATA_WIDTH    (DATA_WIDTH)
    ) D_E_reg (
        .clk        (clk),
        .clr        (FlushE),  //flush for load hazards and branches
        .en         (~StallD),  //advance when Decode not stalled

        .Rs1D       (Rs1D),
        .Rs2D       (Rs2D),
        .RD1D       (RD1D),
        .RD2D       (RD2D),
        .PCD        (PCD),
        .RdD        (RdD),
        .ImmExtD    (ImmExtD),
        .PCPlus4D   (PCPlus4D),

        .RegWriteD  (RegWriteD),
        .ResultSrcD (ResultSrcD_full), //changed from ResultSrcD_isLoad
        .MemWriteD  (MemWriteD),
        .JumpD      (JumpD),
        .BranchD    (BranchD),
        .BranchIsNE_D(BranchIsNE_D),
        .ALUControlD(ALUControlD),
        .ALUSrcD    (ALUSrcD),
        .ByteEnD    (ByteEnD),
        .predict_taken_D(predict_taken_D),

        .Rs1E       (Rs1E),
        .Rs2E       (Rs2E),
        .RD1E       (RD1E),
        .RD2E       (RD2E),
        .PCE        (PCE),
        .RdE        (RdE),
        .ImmExtE    (ImmExtE),
        .PCPlus4E   (PCPlus4E),

        .RegWriteE  (RegWriteE),
        .ResultSrcE (ResultSrcE),
        .MemWriteE  (MemWriteE),
        .JumpE      (JumpE),
        .BranchE    (BranchE),
        .BranchIsNE_E(BranchIsNE_E),
        .ALUControlE(ALUControlE),
        .ALUSrcE    (ALUSrcE),
        .ByteEnE    (ByteEnE),
        .predict_taken_E(predict_taken_E)
    );

endmodule
