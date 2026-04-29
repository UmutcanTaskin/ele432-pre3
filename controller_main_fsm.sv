`timescale 1ns/1ps

// =============================================================================
// controller_main_fsm.sv  -  11-state FSM for the multicycle processor
//   S0  Fetch       : IR <= Mem[PC],  PC <= PC + 4
//   S1  Decode      : ALUOut <= OldPC + Imm  (target / address pre-compute)
//   S2  MemAdr      : ALUOut <= Rs1 + Imm    (effective address)
//   S3  MemRead     : Adr = ALUOut, Data <= Mem[Adr]
//   S4  MemWB       : rd <= Data
//   S5  MemWrite    : Mem[ALUOut] <= rs2
//   S6  ExecuteR    : ALUOut <= rs1 op rs2
//   S7  ALUWB       : rd <= ALUOut
//   S8  ExecuteI    : ALUOut <= rs1 op Imm
//   S9  JAL         : PC <= ALUOut(target);  ALUOut <= OldPC + 4 (return addr)
//   S10 BEQ         : sub for compare; if zero, PC <= ALUOut(target)
// =============================================================================
module controller_main_fsm (
    input  logic       clk,
    input  logic       reset,
    input  logic [6:0] op,
    output logic       Branch,
    output logic       PCUpdate,
    output logic       RegWrite,
    output logic       MemWrite,
    output logic       IRWrite,
    output logic [1:0] ResultSrc,
    output logic [1:0] ALUSrcA,
    output logic [1:0] ALUSrcB,
    output logic       AdrSrc,
    output logic [1:0] ALUOp
);

    typedef enum logic [3:0] {
        Fetch_S0    = 4'd0,
        Decode_S1   = 4'd1,
        MemAdr_S2   = 4'd2,
        MemRead_S3  = 4'd3,
        MemWB_S4    = 4'd4,
        MemWrite_S5 = 4'd5,
        ExecuteR_S6 = 4'd6,
        ALUWB_S7    = 4'd7,
        ExecuteI_S8 = 4'd8,
        JAL_S9      = 4'd9,
        BEQ_S10     = 4'd10
    } state_t;

    state_t state, next_state;

    // State register
    always_ff @(posedge clk or posedge reset) begin
        if (reset) state <= Fetch_S0;
        else       state <= next_state;
    end

    // Next-state + output logic
    always_comb begin
        // -------- safe defaults (so no latches and no stale outputs) --------
        Branch     = 1'b0;
        PCUpdate   = 1'b0;
        RegWrite   = 1'b0;
        MemWrite   = 1'b0;
        IRWrite    = 1'b0;
        ResultSrc  = 2'b00;
        ALUSrcA    = 2'b00;
        ALUSrcB    = 2'b00;
        AdrSrc     = 1'b0;
        ALUOp      = 2'b00;
        next_state = Fetch_S0;

        case (state)
            // ---------------- S0 : Fetch ----------------
            Fetch_S0: begin
                AdrSrc     = 1'b0;     // Adr = PC
                IRWrite    = 1'b1;     // IR <= ReadData
                ALUSrcA    = 2'b00;    // SrcA = PC
                ALUSrcB    = 2'b10;    // SrcB = 4
                ALUOp      = 2'b00;    // ADD
                ResultSrc  = 2'b10;    // Result = ALUResult (PC+4)
                PCUpdate   = 1'b1;     // PC  <= Result
                next_state = Decode_S1;
            end

            // ---------------- S1 : Decode ----------------
            Decode_S1: begin
                ALUSrcA = 2'b01;  // SrcA = OldPC
                ALUSrcB = 2'b01;  // SrcB = ImmExt
                ALUOp   = 2'b00;  // ADD  -> ALUOut <= OldPC + Imm (target / addr)
                case (op)
                    7'b0000011: next_state = MemAdr_S2;   // lw
                    7'b0100011: next_state = MemAdr_S2;   // sw
                    7'b0110011: next_state = ExecuteR_S6; // R-type
                    7'b0010011: next_state = ExecuteI_S8; // I-type ALU (addi, ...)
                    7'b1101111: next_state = JAL_S9;      // jal
                    7'b1100011: next_state = BEQ_S10;     // beq
                    default:    next_state = Fetch_S0;
                endcase
            end

            // ---------------- S2 : MemAdr ----------------
            MemAdr_S2: begin
                ALUSrcA = 2'b10;  // rs1
                ALUSrcB = 2'b01;  // imm
                ALUOp   = 2'b00;  // ADD
                next_state = (op == 7'b0000011) ? MemRead_S3 : MemWrite_S5;
            end

            // ---------------- S3 : MemRead ----------------
            MemRead_S3: begin
                ResultSrc = 2'b00;  // Result = ALUOut (effective address)
                AdrSrc    = 1'b1;   // Adr = Result -> memory address
                next_state = MemWB_S4;
            end

            // ---------------- S4 : MemWB ----------------
            MemWB_S4: begin
                ResultSrc = 2'b01;  // Result = Data (loaded value)
                RegWrite  = 1'b1;
                next_state = Fetch_S0;
            end

            // ---------------- S5 : MemWrite ----------------
            MemWrite_S5: begin
                ResultSrc = 2'b00;  // Adr = ALUOut
                AdrSrc    = 1'b1;
                MemWrite  = 1'b1;
                next_state = Fetch_S0;
            end

            // ---------------- S6 : ExecuteR ----------------
            ExecuteR_S6: begin
                ALUSrcA = 2'b10;  // rs1
                ALUSrcB = 2'b00;  // rs2
                ALUOp   = 2'b10;  // R-type via funct3/funct7
                next_state = ALUWB_S7;
            end

            // ---------------- S7 : ALUWB ----------------
            ALUWB_S7: begin
                ResultSrc = 2'b00;  // Result = ALUOut
                RegWrite  = 1'b1;
                next_state = Fetch_S0;
            end

            // ---------------- S8 : ExecuteI ----------------
            ExecuteI_S8: begin
                ALUSrcA = 2'b10;  // rs1
                ALUSrcB = 2'b01;  // imm
                ALUOp   = 2'b10;  // funct3 selects op (ADD/AND/OR/...)
                next_state = ALUWB_S7;
            end

            // ---------------- S9 : JAL ----------------
            //  PC      <= target  (= OldPC + Imm, currently held in ALUOut)
            //  ALUOut  <= OldPC + 4   (will be written to rd in ALUWB)
            JAL_S9: begin
                ALUSrcA   = 2'b01;  // OldPC
                ALUSrcB   = 2'b10;  // 4
                ALUOp     = 2'b00;  // ADD -> ALUResult = OldPC + 4
                ResultSrc = 2'b00;  // Result = ALUOut (= target from Decode)
                PCUpdate  = 1'b1;   // PC <= target
                next_state = ALUWB_S7;
            end

            // ---------------- S10 : BEQ ----------------
            BEQ_S10: begin
                ALUSrcA   = 2'b10;  // rs1
                ALUSrcB   = 2'b00;  // rs2
                ALUOp     = 2'b01;  // SUB (sets Zero)
                ResultSrc = 2'b00;  // Result = ALUOut (= target from Decode)
                Branch    = 1'b1;   // taken if Zero
                next_state = Fetch_S0;
            end

            default: next_state = Fetch_S0;
        endcase
    end

endmodule
