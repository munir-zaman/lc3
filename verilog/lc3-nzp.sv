// This module defines 
// the nzp registers or status registers as 
// a separate module


module lc3_nzp (
    input logic clk, reset, // clk and reset signals
    input logic nzp_we, // nzp write enable control signal
    input logic [15:0] nzp_data, // nzp data input
    // we use control signals to select the data source
    output logic [2:0] nzp // output status register values
);


    // this is clked since
    // nzp should update on the next rising edge
    always @(posedge clk, posedge reset) begin
        if (reset) begin
            nzp <= 3'b010;
        end
        else begin
            if (nzp_we) begin
                if (nzp_data[15] == 1) begin
                    nzp <= 3'b100; // N
                end
                if (nzp_data == 0) begin
                    nzp <= 3'b010; // Z
                end
                if (nzp_data != 0 && nzp_data[15] != 1) begin
                    nzp <= 3'b001; // P
                end
            end
        end
    end
    
endmodule
