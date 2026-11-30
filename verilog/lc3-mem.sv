// memory module for data and instructions
// just a big array

// 16 bit address and data
// total memory cells is 2^16 = 65536
module lc3_mem (
    input logic clk, reset,
    input logic re1, re2, we1,
    input logic [15:0] ra1, ra2, wa1, wd1,
    output logic [15:0] rd1, rd2
);

    logic [15:0] mem[0:65535];
    integer i;
    always_ff @( posedge clk, posedge reset ) begin
        if (reset) begin
            for (int i = 0; i < 65536; i = i + 1) mem[i] <= 0;
        end
        else begin
            if (we1) begin
                mem[wa1] <= wd1;
            end
        end
    end

    assign rd1 = re1 ? mem[ra1] : 0;
    assign rd2 = re2 ? mem[ra2] : 0;
    
endmodule
