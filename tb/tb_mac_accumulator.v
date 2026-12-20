`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 16:22:04
// Design Name: 
// Module Name: tb_mac_accumulator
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

module tb_mac_acc;
    reg clk = 0, rst = 1, en = 0;
    reg signed [7:0] a = 0, b = 0;
    wire signed [31:0] acc;

    mac_acc uut (.clk(clk), .rst(rst), .en(en), .a(a), .b(b), .acc(acc));

    always #5 clk = ~clk;   // 100 MHz clock

    task feed(input signed [7:0] x, input signed [7:0] y);
        begin
            @(negedge clk);
            a = x; b = y; en = 1;
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;

        feed(1, 5);
        feed(2, 6);
        feed(3, 7);
        feed(4, 8);

        @(negedge clk); en = 0;
        @(negedge clk);

        if (acc === 32'sd70)
            $display("PASS: acc = %0d (expected 70)", acc);
        else
            $display("FAIL: acc = %0d (expected 70)", acc);
        $finish;
    end
endmodule
