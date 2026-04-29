`timescale 1ns/1ps

// =============================================================================
// top.sv  -  Multicycle RISC-V processor + unified memory
// Lab 3 - ELE432
// Module signature exactly matches the lab manual:
//   module top(input  logic clk, reset,
//              output logic [31:0] WriteData, DataAdr,
//              output logic        MemWrite);
// =============================================================================
module top (
    input  logic        clk,
    input  logic        reset,
    output logic [31:0] WriteData,
    output logic [31:0] DataAdr,
    output logic        MemWrite
);

    // Internal signals between processor and memory
    logic [31:0] ReadData;

    // Processor (controller + datapath)
    riscvmulti rv_core (
        .clk      (clk),
        .reset    (reset),
        .Adr      (DataAdr),
        .MemWrite (MemWrite),
        .WriteData(WriteData),
        .ReadData (ReadData)
    );

    // Unified memory (instructions + data)
    memoryID memory_inst (
        .clk(clk),
        .we (MemWrite),
        .a  (DataAdr),
        .wd (WriteData),
        .rd (ReadData)
    );

endmodule
