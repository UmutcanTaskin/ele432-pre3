`timescale 1ns/1ps

// =============================================================================
// memoryID.sv  -  Unified instruction + data memory
//   - 64 words of 32 bits each (256 bytes total)
//   - Combinational read   : rd = RAM[a[7:2]]
//   - Synchronous write    : on posedge clk if we
//   - Initialised from "riscvtest.txt" at simulation start
// =============================================================================
module memoryID (
    input  logic        clk,
    input  logic        we,
    input  logic [31:0] a,
    input  logic [31:0] wd,
    output logic [31:0] rd
);

    logic [31:0] RAM [63:0];

    initial begin
        $readmemh("riscvtest.txt", RAM);
    end

    // word-aligned access (drop the lowest 2 bits)
    assign rd = RAM[a[7:2]];

    always_ff @(posedge clk) begin
        if (we) RAM[a[7:2]] <= wd;
    end

endmodule
