// paramterized sign extension
module sign_extend #(
    parameter input_width = 9,
    parameter output_width = 16
) (
    input logic [input_width-1:0] a,
    output logic [output_width-1:0] ext_a
);

    assign ext_a = {{(output_width-input_width){a[input_width-1]}}, a};
    
endmodule