`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.12.2026 10:48:18
// Design Name: 
// Module Name: mac_array4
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


module mac_array4 (
    input  wire               clk,
    input  wire               rst,
    input  wire               en,
    input  wire signed [7:0]  a0, a1, a2, a3,
    input  wire signed [7:0]  b0, b1, b2, b3,
    output reg  signed [31:0] acc
);
    // four multipliers working at the same time
    (* use_dsp = "yes" *) wire signed [15:0] p0 = a0 * b0;
    (* use_dsp = "yes" *) wire signed [15:0] p1 = a1 * b1;
    (* use_dsp = "yes" *) wire signed [15:0] p2 = a2 * b2;
    (* use_dsp = "yes" *) wire signed [15:0] p3 = a3 * b3;

    // add the four products together
    wire signed [17:0] sum = p0 + p1 + p2 + p3;

    // keep a running total on each clock edge
    always @(posedge clk) begin
        if (rst)
            acc <= 32'sd0;
        else if (en)
            acc <= acc + sum;
    end
endmodule
