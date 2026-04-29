`timescale 1ns/1ps

// =============================================================================
// mux3.sv  -  3-to-1 multiplexer (parameterized width)
//   s = 00 -> d0,  01 -> d1,  10 -> d2  (11 also returns d2)
// =============================================================================
module mux3 #(parameter WIDTH = 8) (
    input  logic [WIDTH-1:0]  d0, d1, d2,
    input  logic [1:0]        s,
    output logic [WIDTH-1:0]  y
);
    assign y = s[1] ? d2 : (s[0] ? d1 : d0);
endmodule
