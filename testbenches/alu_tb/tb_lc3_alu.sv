// test the alu of the lc3 
`timescale 1ns / 10ps

module tb_top;
    logic clk, reset;
    logic [15:0] out_alu_result;
    logic [15:0] out_pc;
    logic [15:0] out_rd1;
    logic [15:0] out_rd2;

    localparam DURATION = 10000;

    always begin
        #5
        clk = ~clk;
    end

    lc3 dut(
        .clk(clk),
        .reset(reset),
        .out_alu_result(out_alu_result),
        .out_pc(out_pc),
        .out_rd1(out_rd1),
        .out_rd2(out_rd2)
    );

    initial begin
        $readmemb("tb_lc3_alu.bin", dut.ifetch.instr_memory.mem);
        clk = 0;
        reset = 0;
        #5
        reset = 1;
        #5
        reset = 0;

        $dumpfile("tb_lc3_alu.vcd");
        $dumpvars(0, tb_top);

        #(DURATION)
        $writememb("output_rf.bin", dut.rf.rf, 0, 7);
        $display("Finished!");
        $finish;
    end

endmodule
