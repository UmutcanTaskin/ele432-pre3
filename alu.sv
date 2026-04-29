`timescale 1ns/1ps

// =============================================================================
// alu.sv  -  6-function ALU
//   000 ADD     001 SUB     010 AND     011 OR     100 XOR     101 SLT (signed)
// (encoding matches aludec.sv)
// =============================================================================
module alu (
    input  logic [31:0] a, b,
    input  logic [2:0]  alucontrol,
    output logic [31:0] result,
    output logic        zero
);

    always_comb begin
        case (alucontrol)
            3'b000: result = a + b;                                   // ADD
            3'b001: result = a - b;                                   // SUB
            3'b010: result = a & b;                                   // AND
            3'b011: result = a | b;                                   // OR
            3'b100: result = a ^ b;                                   // XOR
            3'b101: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
            default: result = 32'bx;
        endcase
    end

    assign zero = (result == 32'd0);

endmodule
