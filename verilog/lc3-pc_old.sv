/*
*   Program Counter
*   ---------------
*   How is this supposed to work??? idk
*   
*   We need to consider all the possible ways PC can change 
*   So we need to look at all the jump type instructions
*   possible cases
*       PC <- PC + 1
*       PC <- PC + 1 + offset
*       PC <- PC + 1 + rf[..] + offset
*       PC <- PC + 1 + rf[..]
*/

`define PC_CONTROL_WIDTH 4
module lc3_pc (
    input logic clk,
    input logic [`PC_CONTROL_WIDTH-1:0] pc_control,
    input logic [8:0] branch_offset,
    input logic [15:0] reg_value,
    input logic [10:0] reg_offset,
    output logic pc
);  
    logic pc_next;

    logic branch_offset_16;
    sign_extend #(
        .input_width(9),
        .output_width(16)
    ) sign_extend_branch_offset(branch_offset, branch_offset_16);

    logic reg_offset_16;
    sign_extend #(
        .input_width(11),
        .output_width(16)
    ) sign_extend_reg_offset(reg_offset, reg_offset_16)

    always_comb begin
        case (pc_control)
            (`PC_CONTROL_WIDTH)'d0  :
                pc_next = pc + 1;
            (`PC_CONTROL_WIDTH)'d1  :
                pc_next = pc + 1 + 
            default: 
                pc_next = pc + 1;
        endcase
    end

    always_ff @(posedge clk) begin
        pc <= pc_next
    end
endmodule