
`timescale 1ns/1ps

module tb_lc3;

    logic clk, reset;

    // Instantiate the entire CPU
    lc3 dut (
        .clk(clk),
        .reset(reset)
    );

    // 10 ns clock
    always #5 clk = ~clk;

    // Simple checking task
    task automatic check16(
        input string name,
        input logic [15:0] actual,
        input logic [15:0] expected
    );
        begin
            if (actual !== expected) begin
                $display("FAILED: %s", name);
                $display("Expected: %h | Got: %h",
                         expected, actual);
                $fatal(1);
            end
            else begin
                $display("PASSED: %s = %h", name, actual);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;

        // Reset CPU
        #12;
        reset = 0;

        // --------------------------------
        // LOAD INSTRUCTIONS INTO IMEM
        // --------------------------------
        // Backdoor initialization for simulation.
        // This avoids needing a separate loader.

        dut.ifetch.instr_memory.mem[0] = 16'hE002;
        // LEA R0, #2

        dut.ifetch.instr_memory.mem[1] = 16'h1225;
        // ADD R1, R0, #5

        dut.ifetch.instr_memory.mem[2] = 16'h1440;
        // ADD R2, R1, R0

        dut.ifetch.instr_memory.mem[3] = 16'h7401;
        // STR R2, R0, #1

        $display("\n===== STARTING LC3 TEST =====\n");

        // --------------------------------
        // INSTRUCTION 1: LEA R0, #2
        // --------------------------------

        @(posedge clk);
        #1;

        check16("PC after LEA", dut.pc, 16'd1);
        check16("R0 after LEA", dut.rf.rf[0], 16'd3);

        // --------------------------------
        // INSTRUCTION 2: ADD R1, R0, #5
        // --------------------------------

        @(posedge clk);
        #1;

        check16("PC after ADD immediate", dut.pc, 16'd2);
        check16("R1 after ADD immediate", dut.rf.rf[1], 16'd8);

        // --------------------------------
        // INSTRUCTION 3: ADD R2, R1, R0
        // --------------------------------

        @(posedge clk);
        #1;

        check16("PC after ADD register", dut.pc, 16'd3);
        check16("R2 after ADD register", dut.rf.rf[2], 16'd11);

        // --------------------------------
        // INSTRUCTION 4: STR R2, R0, #1
        // --------------------------------

        @(posedge clk);
        #1;

        check16("PC after STR", dut.pc, 16'd4);

        check16(
            "Memory[4] after STR",
            dut.data_memory.mem[4],
            16'd11
        );

        // --------------------------------
        // FINISHED
        // --------------------------------

        $display("\n================================");
        $display("       ALL TESTS PASSED!");
        $display("================================\n");

        $finish;

    end

    // Waveform generation
    initial begin
        $dumpfile("lc3.vcd");
        $dumpvars(0, tb_lc3);
    end

endmodule

