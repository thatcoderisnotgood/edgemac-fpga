`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.12.2026 10:59:33
// Design Name: 
// Module Name: relu_quant
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module relu_quant #(parameter SHIFT = 4) (
    input  wire signed [31:0] in_val,
    output reg  signed [7:0]  out_val
);
    // divide by 2^SHIFT (right shift keeps the sign)
    wire signed [31:0] shifted = in_val >>> SHIFT;

    always @* begin
        if (in_val < 0)
            out_val = 8'sd0;            // ReLU: negatives become 0
        else if (shifted > 32'sd127)
            out_val = 8'sd127;          // clamp to the 8-bit maximum
        else
            out_val = shifted[7:0];     // fits in 8 bits
    end
endmodule
