`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 15:53:19
// Design Name: 
// Module Name: tb_mac_unit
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
module tb_mac_unit;
    reg signed [7:0] a, b;
    reg signed [15:0] c;
    wire signed [15:0] result;

    mac_unit uut (
        .a(a), .b(b), .c(c), .result(result)
    );

    initial begin
        // Test case 1: a=5, b=3, c=10. Expected result = 25
        a = 5; b = 3; c = 10;
        #10; // Wait 10 time units
        $display("Test 1 Result: %d (Expected: 25)", result);

        // Test case 2: a=-2, b=4, c=-5. Expected result = -13
        a = -2; b = 4; c = -5;
        #10;
        $display("Test 2 Result: %d (Expected: -13)", result);
        $finish;
    end
endmodule
