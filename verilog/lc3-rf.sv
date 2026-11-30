/*
*   Register File
*   -------------
*   Instructions need to read at most 2 registers and 
*   write to at most 1 register at a time
*   
*   We have 8 registers, so 3 bit addresses
*/
`define WIDTH 16
`define RADDR_WIDTH 3
`define RF_SIZE 8
module lc3_rf (
    input logic clk, reset,                        // we need a clk :P
    input logic re1,                               // read enable 1
    input logic re2,                               // read enable 2
    input logic [`RADDR_WIDTH-1:0] ra1,            // read address 1
    input logic [`RADDR_WIDTH-1:0] ra2,            // read address 2
    input logic we1,                               // write enable 1
    input logic [`RADDR_WIDTH-1:0] wa1,            // write address 1 
    input logic [`WIDTH-1:0] wd1,                  // write data 1
    output logic [`WIDTH-1:0] rd1,                 // read data 1
    output logic [`WIDTH-1:0] rd2                  // read data 2
);

    // rf is just a big ass array
    logic [`WIDTH-1:0] rf[RF_SIZE-1:0];

    // write on next clock edge
    // so current data is un-modified 
    // so we can do stuff like R2 <- R2 + R3
    integer i;
    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            // https://stackoverflow.com/questions/20356857/how-to-set-all-the-bits-to-be-0-in-a-two-dimensional-array-in-verilog
            for (i = 0; i < 8; i = i + 1) rf[i] <= 0;
        end
        else begin
            if (we1) begin
                rf[wa1] <= wd1;
            end
        end
    end 

    // read immediately
    assign rd1 = re1 ? rf[ra1] : 0;
    assign rd2 = re2 ? rf[ra2] : 0;
    
endmodule