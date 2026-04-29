`timescale 1ns/1ps

// =============================================================================
// regfile.sv  -  32 x 32-bit register file
//   - 2 combinational read ports (rd1, rd2)
//   - 1 synchronous write port (we3, wd3 on rising clk)
//   - x0 hardwired to 0
// =============================================================================
module regfile (
    input  logic        clk,
    input  logic        we3,
    input  logic [4:0]  a1, a2, a3,
    input  logic [31:0] wd3,
    output logic [31:0] rd1, rd2
);

    logic [31:0] rf [31:0];

    always_ff @(posedge clk) begin
        if (we3) rf[a3] <= wd3;
    end

    assign rd1 = (a1 != 5'd0) ? rf[a1] : 32'd0;
    assign rd2 = (a2 != 5'd0) ? rf[a2] : 32'd0;

endmodule
