// top level module

// how should the top level module look like

// I HAVE OFFICIALLY LOST THE PLOT :P
// BUT WE CARRY ON

// we'll need a parameterized memory module?
// so we can use the same module for both instruction and data memory
module lc3 (
    input logic clk, reset,
    output logic [15:0] out_alu_result, 
    output logic [15:0] out_pc,
    output logic [15:0] out_rd1,
    output logic [15:0] out_rd2
);  

    // INSTRUCTION FETCH

    // pc and instr
    logic [15:0] pc, pc_next, pc_plus_1;
    logic [15:0] instr;

    // just a high level wrapper around pc and instr memory
    lc3_ifetch ifetch(
        .clk(clk), .reset(reset),
        .pc(pc), .pc_next(pc_next), 
        .instr(instr)
    );

    assign pc_plus_1 = pc + 1;

    // INSTRUCTION DECODE

    // fetch opcode and other parts of the instr
    logic [3:0] opcode;
    logic instr5, instr11;
    logic [2:0] instr_nzp;
    assign opcode = instr[15:12];
    assign instr11 = instr[11]; 
    assign instr5 = instr[5];
    assign instr_nzp = instr[11:9];

    // dr, sr, sr1, sr2, imm5, PCoffset9, PCoffset11, offset6, BaseR
    logic [2:0] dr, sr, sr1, sr2, BaseR;
    assign dr = instr[11:9];
    assign sr = instr[11:9]; 
    assign sr1 = instr[8:6]; 
    assign sr2 = instr[2:0];
    assign BaseR = instr[8:6];

    // **sign extended** immediate and offset values
    logic [15:0] imm5, PCoffset9, PCoffset11, offset6;
    // temp values
    logic [4:0] _imm5;
    logic [5:0] _offset6;
    logic [8:0] _PCoffset9;
    logic [10:0] _PCoffset11;

    assign _imm5 = instr[4:0];
    assign _offset6 = instr[5:0];
    assign _PCoffset9 = instr[8:0];
    assign _PCoffset11 = instr[10:0];

    // sign extend the temp values
    sign_extend #(
        .input_width(5), .output_width(16)
    ) sext_imm5 (
        .a(_imm5), .ext_a(imm5)
    );
    sign_extend #(
        .input_width(6), .output_width(16)
    ) sext_offset6(
        .a(_offset6), .ext_a(offset6)
    );
    sign_extend #(
        .input_width(9), .output_width(16)
    ) sext_PCoffset9 (
        .a(_PCoffset9), .ext_a(PCoffset9)
    );
    sign_extend #(
        .input_width(11), .output_width(16)
    ) sext_PCoffset11 (
        .a(_PCoffset11), .ext_a(PCoffset11)
    );

    // definitions
    // rf
    logic [2:0] ra1, ra2, wa1;
    logic [15:0] rd1, rd2, wd1;
    // alu
    logic [15:0] alu_src_a, alu_src_b;
    logic [15:0] alu_result;
    // nzp
    logic [15:0] nzp_data; 
    logic [2:0] nzp;
    // data memory
    logic [15:0] data_ra1, data_ra2, data_wa1;
    logic [15:0] data_rd1, data_rd2, data_wd1;

    // CONTROL UNIT

    // control signals for rf
    logic re1, re2, we1;
    logic ra1_control, ra2_control, wa1_control;
    logic [1:0] wd1_control;
    // control signals for alu
    logic [1:0] alu_control;
    logic alu_src_a_control;
    logic [2:0] alu_src_b_control;
    // control signals for data memory
    logic data_re1, data_re2, data_we1;
    logic data_ra1_control;
    logic data_ra2_control;
    logic data_wa1_control;
    logic data_wd1_control;
    // control signals for nzp
    logic nzp_we;
    logic nzp_data_control;
    // control signals for pc next
    logic [1:0] pc_next_control;

    // this is awful 0_0
    lc3_control control_unit(
        .opcode(opcode), .instr5(instr5), .instr11(instr11),
        .nzp(nzp), .instr_nzp(instr_nzp), 
        .re1(re1), .re2(re2), .we1(we1), 
        .ra1_control(ra1_control), .ra2_control(ra2_control), 
        .wa1_control(wa1_control), .wd1_control(wd1_control),
        .alu_control(alu_control), .alu_src_a_control(alu_src_a_control), 
        .alu_src_b_control(alu_src_b_control), 
        .data_re1(data_re1), .data_re2(data_re2), .data_we1(data_we1), 
        .data_ra1_control(data_ra1_control), .data_ra2_control(data_ra2_control),
        .data_wa1_control(data_wa1_control), .data_wd1_control(data_wd1_control),
        .nzp_we(nzp_we), .nzp_data_control(nzp_data_control), 
        .pc_next_control(pc_next_control)
    );

    // REGISTER FILE

    always_comb begin
        case (ra1_control)
            1'b0:
                ra1 = sr1;
            1'b1:
                ra1 = sr;
        endcase

        case (ra2_control) 
            1'b0:
                ra2 = sr2;
            1'b1:
                ra2 = sr;
        endcase

        case (wa1_control) 
            1'b0:
                wa1 = dr;
            1'b1:
                wa1 = 3'b111; // R7 -> 3'b111
        endcase

        case (wd1_control) 
            2'd0:
                wd1 = alu_result;
            2'd1:
                wd1 = data_rd1;
            2'd2:
                wd1 = data_rd2;
            2'd3:
                wd1 = pc_plus_1;
            default:
                wd1 = alu_result;
        endcase
    end

    lc3_rf rf(
        .clk(clk), .reset(reset),
        .re1(re1), .re2(re2), .we1(we1),
        .ra1(ra1), .ra2(ra2), .wa1(wa1),
        .rd1(rd1), .rd2(rd2), .wd1(wd1)
    );

    // ALU

    always_comb begin
        case (alu_src_a_control)
            1'b0:
                alu_src_a = rd1;
            1'b1:
                alu_src_a = pc_plus_1;
        endcase

        case (alu_src_b_control)
            3'd0:
                alu_src_b = rd2;
            3'd1:
                alu_src_b = imm5;
            3'd2:
                alu_src_b = PCoffset9;
            3'd3:
                alu_src_b = offset6;
            3'd4:
                alu_src_b = PCoffset11;
            default:
                alu_src_b = rd2;
        endcase
    end

    lc3_alu alu(
        .alu_control(alu_control),
        .alu_src_a(alu_src_a), .alu_src_b(alu_src_b),
        .alu_result(alu_result)
    );

    // Data Memory

    always_comb begin
        case (data_ra1_control)
            1'b0:
                data_ra1 = alu_result;
            default:
                data_ra1 = alu_result;
        endcase

        case (data_ra2_control)
            1'b0:
                data_ra2 = data_rd1;
            default:
                data_ra2 = data_rd1;
        endcase

        case (data_wa1_control)
            1'b0:
                data_wa1 = alu_result;
            1'b1:
                data_wa1 = data_rd1;
            default:
                data_wa1 = alu_result;
        endcase

        case (data_wd1_control)
            1'b0:
                data_wd1 = rd1;
            1'b1:
                data_wd1 = rd2;
            default:
                data_wd1 = rd1;
        endcase
    end

    lc3_mem data_memory(
        .clk(clk), .reset(reset), 
        .re1(data_re1), .re2(data_re2), .we1(data_we1),
        .ra1(data_ra1), .ra2(data_ra2), .wa1(data_wa1),
        .wd1(data_wd1), .rd1(data_rd1), .rd2(data_rd2)
    );

    // nzp logic
    assign nzp_data = wd1;

    lc3_nzp nzp_register(
        .clk(clk), .reset(reset),
        .nzp_we(nzp_we), .nzp_data(nzp_data), 
        .nzp(nzp)
    );

    // PC Next Logic

    always_comb begin
        case (pc_next_control)
            2'd0:
                pc_next = pc_plus_1;
            2'd1:
                pc_next = rd1;
            2'd2:
                pc_next = alu_result;
            default:
                pc_next = pc_plus_1;
        endcase
    end

    assign out_alu_result = alu_result;
    assign out_pc = pc;
    assign out_rd1 = rd1;
    assign out_rd2 = rd2;
    
endmodule
