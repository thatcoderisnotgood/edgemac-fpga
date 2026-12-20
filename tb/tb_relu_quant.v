
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.12.2026 11:00:54
// Design Name: 
// Module Name: tb_relu_quant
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
`timescale 1ns / 1ps

module tb_relu_quant;
    reg  signed [31:0] in_val;
    wire signed [7:0]  out_val;

    relu_quant #(.SHIFT(4)) uut (.in_val(in_val), .out_val(out_val));

    task check(input signed [31:0] x, input signed [7:0] expected);
        begin
            in_val = x;
            #10;
            if (out_val === expected)
                $display("PASS: in=%0d out=%0d (expected %0d)", x, out_val, expected);
            else
                $display("FAIL: in=%0d out=%0d (expected %0d)", x, out_val, expected);
        end
    endtask

    initial begin
        check(70,    4);     // 70 / 16 = 4
        check(84,    5);     // 84 / 16 = 5
        check(-13,   0);     // negative becomes 0 (ReLU)
        check(0,     0);
        check(2032,  127);   // 2032 / 16 = 127 exactly
        check(5000,  127);   // too big, clamped to 127
        $finish;
    end
endmodule


