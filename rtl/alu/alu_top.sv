//no alu top for pipeline

// module alu_top #(
//     parameter ADDRESS_WIDTH = 5,
//     parameter DATA_WIDTH = 32,
//     parameter CONTROL_WIDTH = 3
// )(
//     //recall rs1, rs2 are the adresses of registers, with value 
//     //ALUop1, ALUop2
//     input logic clk,
//     input logic RegWrite,
//     input logic ALUsrc,
//     input logic [ADDRESS_WIDTH-1:0] rs1,
//     input logic [ADDRESS_WIDTH-1:0] rs2,
//     input logic [ADDRESS_WIDTH-1:0] rd,
//     input logic [DATA_WIDTH-1:0] ImmOp,
//     input logic [CONTROL_WIDTH-1:0] ALUctrl,
//     output logic [DATA_WIDTH-1:0] ALUout,
//     output logic [DATA_WIDTH-1:0] a0,
//     output logic EQ
// );

//     logic [DATA_WIDTH-1:0] ALUop1;
//     logic [DATA_WIDTH-1:0] regOp2;
//     logic [DATA_WIDTH-1:0] ALUop2;

//     reg_file #(
//         .ADDRESS_WIDTH(ADDRESS_WIDTH),
//         .DATA_WIDTH(DATA_WIDTH)
//     ) reg_file_inst (
//         .clk(clk),
//         .WE3(RegWrite),
//         .AD1(rs1),
//         .AD2(rs2),
//         .AD3(rd),
//         .WD3(ALUout),
//         .RD1(ALUop1),
//         .RD2(regOp2),
//         .a0(a0)
//     );

//     alusrc #(
//         .DATA_WIDTH(DATA_WIDTH)
//     ) alusrc_inst (
//         .regOp2(regOp2),
//         .ImmOp(ImmOp),
//         .ALUsrc(ALUsrc),
//         .ALUop2(ALUop2)
//     );

//     alu #(
//         .DATA_WIDTH(DATA_WIDTH),
//         .CONTROL_WIDTH(CONTROL_WIDTH)
//     ) alu_inst (
//         .ALUop1(ALUop1),
//         .ALUop2(ALUop2),
//         .ALUctrl(ALUctrl),
//         .ALUout(ALUout),
//         .EQ(EQ)
//     );

//     data_mem #(
//         .DATA_WIDTH(DATA_WIDTH),
//         .ADDRESS_WIDTH(32),
//         .MEMORY_SIZE(1024),
//         .BASE_ADDRESS(32'h0001_FFFF)
//     ) data_mem_inst (
//         .clk(clk),
//         .WE(ALUout),
//         .ALUResult(ALUout),
//         .WD(regOp2),
//         .RD(ReadData)
//     );

//     res_mux #(
//         .ADDRESS_WIDTH(ADDRESS_WIDTH),
//         .DATA_WIDTH(DATA_WIDTH)
//     ) res_mux_inst (
//         .RD(ReadData),
//         .ALUResult(ALUout),
//         .ALUsrc(ALUsrc),
//         .Result(ALUout)
//     );

// endmodule


