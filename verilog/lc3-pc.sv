/*
*   Program Counter
*   ---------------
*   How is this supposed to work??? idk
*   
*/

module lc3_pc (
    input logic clk, reset,
    input logic [15:0] pc_next,
    output logic [15:0] pc
);  
    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            pc <= 16'd0;
        end
        else begin
            pc <= pc_next;
        end
    end
endmodule
