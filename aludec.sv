`timescale 1ns/1ps

// =============================================================================
// aludec.sv  -  Generates ALUControl from ALUOp + funct3 + funct7b5
//   ALUOp = 00 : ADD (loads, stores, jal, fetch)
//   ALUOp = 01 : SUB (beq comparison)
//   ALUOp = 10 : R-type / I-type ALU, decoded by funct3 (and funct7b5 for sub)
// =============================================================================
module aludec (
    input  logic       opb5,
    input  logic [2:0] funct3,
    input  logic       funct7b5,
    input  logic [1:0] ALUOp,
    output logic [2:0] ALUControl
);

    logic RtypeSub;
    assign RtypeSub = funct7b5 & opb5;  // true only for R-type sub

    always_comb begin
        case (ALUOp)
            2'b00:   ALUControl = 3'b000;  // ADD
            2'b01:   ALUControl = 3'b001;  // SUB
            default: begin                 // 2'b10 : R-type or I-type ALU
                case (funct3)
                    3'b000:  ALUControl = RtypeSub ? 3'b001 : 3'b000; // sub / add(i)
                    3'b010:  ALUControl = 3'b101;                     // slt(i)
                    3'b100:  ALUControl = 3'b100;                     // xor(i)
                    3'b110:  ALUControl = 3'b011;                     // or(i)
                    3'b111:  ALUControl = 3'b010;                     // and(i)
                    default: ALUControl = 3'bxxx;
                endcase
            end
        endcase
    end

endmodule
