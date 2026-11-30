// take insturction
// spit out control signals

// for our single cycle processor
// control unit is combinational
// since everything happens in one cycle
// so we dont need any clk signals as input 

// we can remove some unnecessary control signals
// but lets ignore that for now

// the main job of the control unit 
// is to output the proper control signals
// based on the instruction or opcode
// this controls the flow of data, alu operation
// and pc_next value

module lc3_control (
    input logic [3:0] opcode,
    input logic instr5, input logic instr11,
    // 16 bit program counter for addressing n stuff
    input logic [15:0] pc,
    // register file controls
    output logic re1, re2, we1,
    output logic ra1_control,
    output logic ra2_control,
    output logic wa1_control,
    output logic [1:0] wd1_control,
    // alu controls
    output logic [1:0] alu_control,
    output logic alu_src_a_control,
    output logic [1:0] alu_src_b_control,
    // data memory controls
    output logic data_re1, data_re2, data_we1,
    output logic data_ra1_control,
    output logic data_ra2_control,
    output logic data_wa1_control,
    output logic data_wd1_control,
    // nzp control signals
    output logic nzp_we,
    output logic nzp_data_control,
    // pc next control signal
    output logic [1:0] pc_next_control
);
    assign pc_plus_1 = pc + 1;
    always_comb begin
        // default values
        re1 = 0; re2 = 0; we1 = 0;
        ra1_control = 0; ra2_control = 0; 
        wa1_control = 0; wd1_control = 0;

        alu_control = 0;
        alu_src_a_control = 0; alu_src_b_control = 0;

        data_re1 = 0; data_re2 = 0; data_we1 = 0;
        data_ra1_control = 0; data_ra2_control = 0;
        data_wa1_control = 0; data_wd1_control = 0;

        nzp_we = 0; nzp_data_control = 0;

        pc_next_control = 0;

        case (opcode)
            // arithmetic instructions
            4'b0001:
                begin
                // ADD
                // register file controls
                re1 = 1; re2 = 1; we1 = 1;
                ra1_control = 0; // SR1
                ra2_control = 0; // SR2
                wa1_control = 0; // DR
                wd1_control = 0; // alu_result
                // alu controls
                alu_control = 2'd0;
                alu_src_a_control = 0; // rd1
                // 0 -> rf[SR2] or rd2
                // 1 -> sign_ext(imm5)
                alu_src_b_control = instr5 ? 1 : 0;
                // data controls
                // default values
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            4'b0101:
                begin
                // AND
                // register file controls
                re1 = 1; re2 = 1; we1 = 1;
                ra1_control = 0; // SR1
                ra2_control = 0; // SR2
                wa1_control = 0; // DR
                wd1_control = 0; // alu_result
                // alu controls
                alu_control = 2'd1;
                alu_src_a_control = 0; // rd1
                // 0 -> rf[SR2] or rd2
                // 1 -> sign_ext(imm5)
                alu_src_b_control = instr5 ? 1 : 0;
                // data controls
                // default values
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            4'b1001:
                begin
                // NOT
                // register file controls
                re1 = 1; re2 = 0; we1 = 1;
                ra1_control = 0; // SR1
                wa1_control = 0; // DR
                wd1_control = 0; // alu_result
                // alu controls
                alu_control = 2'd2;
                alu_src_a_control = 0; // rd1
                // data controls
                // default values
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            // Load instructions
            4'b0010:
                begin
                // LD
                // register file controls
                re1 = 0; re2 = 0; we1 = 1;
                wa1_control = 0; // DR
                wd1_control = 1; // data_rd1
                // alu controls
                alu_control = 2'd0; // addition 
                alu_src_a_control = 1; // PC + 1
                alu_src_b_control = 2; // PCoffset9
                // data memory controls
                data_re1 = 1; data_re2 = 0; data_we1 = 0;
                data_ra1_control = 0; // alu_result
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            4'b0110:
                begin
                // LDR
                // register file controls
                re1 = 1; re2 = 0; we1 = 1;
                ra1_control = 0; // BaseR or SR1
                wa1_control = 0; // DR
                wd1_control = 1; // data_rd1
                // alu controls
                alu_control = 2'd0; // addition
                alu_src_a_control = 0; // rd1
                alu_src_b_control = 3; // offset6
                // data memory controls
                data_re1 = 1; data_re2 = 0; data_we1 = 0;
                data_ra1_control = 0; // alu_result
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            4'b1010:
                begin
                // LDI
                // register file controls
                re1 = 0; re2 = 0; we1 = 1;
                wa1_control = 0; // DR
                wd1_control = 2; // data_rd2
                // alu controls
                alu_control = 2'd0; // addition
                alu_src_a_control = 1; // PC + 1
                alu_src_b_control = 2; // PCoffset9
                // data memory controls
                data_re1 = 1; data_re2 = 1; data_we1 = 0;
                data_ra1_control = 0; // alu_result
                data_ra2_control = 0; // data_rd1
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            4'b1110:
                begin
                // LEA
                // register file controls
                re1 = 0; re2 = 0; we1 = 1;
                wa1_control = 0; // DR
                wd1_control = 0; // alu_result
                // alu controls
                alu_control = 2'd0; // addition
                alu_src_a_control = 1; // PC + 1
                alu_src_b_control = 2; // PCoffset9
                // data memory controls
                // defaults
                // nzp controls
                nzp_we = 1;
                nzp_data_control = 0; // DR or wd1
                end
            // Store instructions
            4'b0011:
                begin
                // ST
                // register file controls
                re1 = 1; re2 = 0; we1 = 0;
                ra1_control = 1; // SR
                // alu controlS
                alu_control = 2'd0; // addition
                alu_src_a_control = 1; // PC + 1
                alu_src_b_control = 2; // PCoffset9
                // data memory controls
                data_re1 = 0; data_re2 = 0; data_we1 = 1;
                data_wa1_control = 0; // alu_result
                data_wd1_control = 0; // rd1
                end
            4'b1011:
                begin
                // STI
                // register file controls
                re1 = 1; re2 = 0; we1 = 0;
                ra1_control = 1; // SR
                // alu controls
                alu_control = 2'd0; // addition
                alu_src_a_control = 1; // PC + 1
                alu_src_b_control = 2; // PCoffset9
                // data memory controls
                data_re1 = 1; data_re2 = 0; data_we1 = 1;
                data_ra1_control = 0; // alu_result
                data_wa1_control = 1; // data_rd1
                data_wd1_control = 0; // rd1
                end
            4'b0111:
                begin
                // STR
                // register file controls
                re1 = 1; re2 = 1; we1 = 0;
                ra1_control = 0; // SR1 or BaseR
                ra2_control = 1; // SR
                // alu controls
                alu_control = 2'd0; // addition
                alu_src_a_control = 0; // rd1
                alu_src_b_control = 3; // offset6
                // data memory controls
                data_re1 = 0; data_re2 = 0; data_we1 = 1;
                data_wa1_control = 0; // alu_result
                data_wd1_control = 0; // rd1
                end
            4'b1100:
                begin
                // JMP
                // select BaseR as pc_next
                // register file controls
                re1 = 1; re2 = 0; we1 = 0;
                ra1_control = 0; // SR1 or BaseR
                // pc next controls
                pc_next_control = 1; // rd1 or BaseR
                end
            4'b0100:
                begin
                    if (instr11 == 0) begin
                        // JSR
                        // write PC+1 to R7
                        // pc_next = PC + 1 + PCoffset11
                        // register file controls
                        re1 = 0; re2 = 0; we1 = 1;
                        wa1_control = 1; // hard wired to R7 or 111
                        wd1_control = 3; // PC + 1
                        // alu controls
                        alu_control = 2'd0; // addition
                        alu_src_a_control = 1; // PC + 1
                        alu_src_b_control = 4; // PCoffset11
                        // data memory controls
                        // defaults
                        // pc next controls
                        pc_next_control = 2; // alu_result
                    end 
                    else begin
                        // JSRR
                        // write PC+1 to R7
                        // pc_next = rf[BaseR]
                        // register file controls
                        re1 = 1; re2 = 0; we1 = 1;
                        ra1_control = 0; // SR1 or BaseR
                        wa1_control = 1; // hard wired to R7 or 111
                        wd1_control = 3; // PC + 1
                        // alu controls
                        // defualts
                        // data memory controls
                        // defaults
                        // pc next controls
                        pc_next_control = 1; // rd1 or BaseR
                    end
                end
            4'b0000:
                begin
                // BR
                // Move to Branch Location 
                // If nzp is properly set
                // for now, lets just do this by selecting 
                // br_addr on pc_next
                // where br_addr will be determined somewhere else
                // idk how to better approach this
                pc_next_control = 3; // Selects br_addr
                end
        endcase
    end

endmodule
