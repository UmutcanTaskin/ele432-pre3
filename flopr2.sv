`timescale 1ns/1ps

// =============================================================================
// flopr2.sv  -  Dual resettable D flip-flop (used to pipeline regfile outputs)
// =============================================================================
module flopr2 #(parameter WIDTH = 8) (
    input  logic              clk, reset,
    input  logic [WIDTH-1:0]  d1, d2,
    output logic [WIDTH-1:0]  q1, q2
);
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            q1 <= '0;
            q2 <= '0;
        end else begin
            q1 <= d1;
            q2 <= d2;
        end
    end
endmodule
