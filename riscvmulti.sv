`timescale 1ns/1ps

// =============================================================================
// riscvmulti.sv  -  Multicycle RISC-V core (controller + datapath)
// =============================================================================
module riscvmulti (
    input  logic        clk,
    input  logic        reset,
    output logic [31:0] Adr,        // memory address (instr or data)
    output logic        MemWrite,
    output logic [31:0] WriteData,  // data to write to memory
    input  logic [31:0] ReadData    // data read from memory
);

    // Inter-module signals
    logic        AdrSrc, RegWrite, IRWrite, PCWrite, Zero;
    logic [31:0] Instr;
    logic [1:0]  ResultSrc, ImmSrc, ALUSrcA, ALUSrcB;
    logic [2:0]  ALUControl;

    controller c (
        .clk       (clk),
        .reset     (reset),
        .op        (Instr[6:0]),
        .funct3    (Instr[14:12]),
        .funct7b5  (Instr[30]),
        .zero      (Zero),
        .immsrc    (ImmSrc),
        .alusrca   (ALUSrcA),
        .alusrcb   (ALUSrcB),
        .resultsrc (ResultSrc),
        .adrsrc    (AdrSrc),
        .alucontrol(ALUControl),
        .irwrite   (IRWrite),
        .pcwrite   (PCWrite),
        .regwrite  (RegWrite),
        .memwrite  (MemWrite)
    );

    datapath dp (
        .clk       (clk),
        .reset     (reset),
        .ImmSrc    (ImmSrc),
        .ResultSrc (ResultSrc),
        .ALUSrcA   (ALUSrcA),
        .ALUSrcB   (ALUSrcB),
        .AdrSrc    (AdrSrc),
        .PCWrite   (PCWrite),
        .IRWrite   (IRWrite),
        .RegWrite  (RegWrite),
        .ALUControl(ALUControl),
        .ReadData  (ReadData),
        .Adr       (Adr),
        .Instr     (Instr),
        .Zero      (Zero),
        .WriteData (WriteData)
    );

endmodule
