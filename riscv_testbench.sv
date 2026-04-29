`timescale 1ns/1ps

// =============================================================================
// riscv_testbench.sv  -  Self-checking testbench
//   Pass condition : a write of 25 (0x19) to address 100 (0x64)
//   Fail condition : any other write that is NOT to address 96
// =============================================================================
module testbench ();

    logic        clk;
    logic        reset;
    logic [31:0] WriteData, DataAdr;
    logic        MemWrite;

    // Device under test
    top dut (clk, reset, WriteData, DataAdr, MemWrite);

    // Reset
    initial begin
        reset <= 1'b1;
        #22;
        reset <= 1'b0;
    end

    // Clock : 10 ns period
    always begin
        clk <= 1'b1; #5;
        clk <= 1'b0; #5;
    end

    // Result checker
    always @(negedge clk) begin
        if (MemWrite) begin
            if (DataAdr === 32'd100 && WriteData === 32'd25) begin
                $display("Simulation succeeded");
                $stop;
            end else if (DataAdr !== 32'd96) begin
                $display("Simulation failed");
                $stop;
            end
        end
    end

endmodule
