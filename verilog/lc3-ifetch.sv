// fetch instructions from instruction memory

module lc3_ifetch (
    input logic clk, reset,
    input logic [15:0] pc_next,
    output logic [15:0] pc,
    output logic [15:0] instr
);

    lc3_pc program_counter(
        .clk(clk), .reset(reset), 
        .pc(pc), .pc_next(pc_next)
    );

    logic instr_re1, instr_re2, instr_we1;
    logic [15:0] instr_ra1, instr_ra2, instr_wa1;
    logic [15:0] instr_rd1, instr_rd2, instr_wd1;

    assign instr_re1 = 1;
    assign instr_re2 = 0;
    assign instr_we1 = 0;

    assign instr_ra1 = pc;
    assign instr_ra2 = 0;
    assign instr_wa1 = 0;
    assign instr_wd1 = 0;

    lc3_mem instr_memory(
        .clk(clk), .reset(reset), 
        .re1(instr_re1), .re2(instr_re2), .we1(instr_we1),
        .ra1(instr_ra1), .ra2(instr_ra2), .wa1(instr_wa1),
        .rd1(instr_rd1), .rd2(instr_rd2), .wd1(instr_wd1)
    );

    assign instr = instr_rd1;
    
endmodule
