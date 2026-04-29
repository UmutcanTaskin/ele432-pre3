`timescale 1ns/1ps

// =============================================================================
// mux2.sv  -  2-to-1 multiplexer (parameterized width)
// =============================================================================
module mux2 #(parameter WIDTH = 8) (
    input  logic [WIDTH-1:0]  d0, d1,
    input  logic              s,
    output logic [WIDTH-1:0]  y
);
    assign y = s ? d1 : d0;
endmodule
