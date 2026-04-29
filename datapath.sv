`timescale 1ns/1ps

// =============================================================================
// datapath.sv  -  Multicycle datapath (Figure 1 of the lab manual)
//
//   PC -> [pcreg]  -> Adr-mux (PC | Result) -> Adr
//   Mem(ReadData)  -> Instr/OldPC reg (regA, en=IRWrite)
//   Mem(ReadData)  -> Data reg (always loads)
//   regfile        -> Rd1, Rd2 -> rfoutput reg -> Rd1_old, WriteData
//   ALU            -> ALUResult -> ALUOut reg
//   Result mux     -> 00:ALUOut  01:Data  10:ALUResult
// =============================================================================
module datapath (
    input  logic        clk, reset,
    input  logic [1:0]  ImmSrc,
    input  logic [1:0]  ResultSrc, ALUSrcA, ALUSrcB,
    input  logic        AdrSrc, PCWrite, IRWrite,
    input  logic        RegWrite,
    input  logic [2:0]  ALUControl,
    input  logic [31:0] ReadData,
    output logic [31:0] Adr, Instr,
    output logic        Zero,
    output logic [31:0] WriteData
);

    logic [31:0] PC, OldPC;
    logic [31:0] ImmExt, Data;
    logic [31:0] Rd1, Rd2, Rd1_old;
    logic [31:0] SrcA, SrcB;
    logic [31:0] ALUResult, ALUOut, Result;

    // ---------------- PC and address selection ----------------
    flopenr #(32) pcreg  (clk, reset, PCWrite, Result, PC);
    mux2    #(32) adrmux (PC, Result, AdrSrc, Adr);

    // ---------------- IR / Old-PC (enabled in Fetch only) ----------------
    flopenr2 #(32) regA (clk, reset, IRWrite, PC, ReadData, OldPC, Instr);

    // ---------------- Read-data register (for lw) ----------------
    flopr #(32) datareg (clk, reset, ReadData, Data);

    // ---------------- Register file ----------------
    regfile rf (
        .clk(clk),
        .we3(RegWrite),
        .a1 (Instr[19:15]),
        .a2 (Instr[24:20]),
        .a3 (Instr[11:7]),
        .wd3(Result),
        .rd1(Rd1),
        .rd2(Rd2)
    );

    // Pipeline reads one cycle so that they are stable while the FSM
    // walks through subsequent states (Rd1_old -> SrcA mux, WriteData -> SrcB / sw)
    flopr2 #(32) rfoutput (clk, reset, Rd1, Rd2, Rd1_old, WriteData);

    // ---------------- Immediate extender ----------------
    extend ext (
        .instr (Instr[31:7]),
        .immsrc(ImmSrc),
        .immext(ImmExt)
    );

    // ---------------- ALU operand muxes ----------------
    // SrcA: 00 = PC (Fetch),  01 = OldPC (Decode/JAL),  10 = Rd1_old (Execute)
    mux3 #(32) srcamux (PC, OldPC, Rd1_old, ALUSrcA, SrcA);
    // SrcB: 00 = WriteData(rs2),  01 = ImmExt,  10 = constant 4
    mux3 #(32) srcbmux (WriteData, ImmExt, 32'd4, ALUSrcB, SrcB);

    // ---------------- ALU + ALUOut register ----------------
    alu   alu_inst (SrcA, SrcB, ALUControl, ALUResult, Zero);
    flopr #(32) aluoutreg (clk, reset, ALUResult, ALUOut);

    // ---------------- Result mux (drives PC + RegFile WD3 + Adr-mux) ----------------
    // 00 : ALUOut       (R/I result, loaded address, branch target)
    // 01 : Data         (lw)
    // 10 : ALUResult    (PC+4 in Fetch)
    mux3 #(32) resultmux (ALUOut, Data, ALUResult, ResultSrc, Result);

endmodule
