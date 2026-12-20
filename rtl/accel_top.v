`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.12.2026 11:15:32
// Design Name: 
// Module Name: accel_top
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

module accel_top (
    input  wire               clk,
    input  wire               rst,
    input  wire               en,
    input  wire signed [7:0]  a0, a1, a2, a3,
    input  wire signed [7:0]  b0, b1, b2, b3,
    output wire signed [31:0] acc,
    output wire signed [7:0]  out_val
);
    // stage 1: four parallel multipliers plus accumulator
    mac_array4 u_mac (
        .clk(clk), .rst(rst), .en(en),
        .a0(a0), .a1(a1), .a2(a2), .a3(a3),
        .b0(b0), .b1(b1), .b2(b2), .b3(b3),
        .acc(acc)
    );

    // stage 2: ReLU plus shrink to 8 bits
    relu_quant #(.SHIFT(4)) u_act (
        .in_val(acc),
        .out_val(out_val)
    );
endmodule
