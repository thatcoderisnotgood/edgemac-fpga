`timescale 1ns / 1ps

module tb_mac_array4;
    reg clk = 0, rst = 1, en = 0;
    reg signed [7:0] a0=0, a1=0, a2=0, a3=0;
    reg signed [7:0] b0=0, b1=0, b2=0, b3=0;
    wire signed [31:0] acc;

    mac_array4 uut (
        .clk(clk), .rst(rst), .en(en),
        .a0(a0), .a1(a1), .a2(a2), .a3(a3),
        .b0(b0), .b1(b1), .b2(b2), .b3(b3),
        .acc(acc)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;

        // Cycle 1: 1*5 + 2*6 + 3*7 + 4*8 = 70
        @(negedge clk);
        a0=1; a1=2; a2=3; a3=4;
        b0=5; b1=6; b2=7; b3=8;
        en = 1;

        @(negedge clk);
        if (acc === 32'sd70) $display("PASS 1: acc = %0d (expected 70)", acc);
        else                 $display("FAIL 1: acc = %0d (expected 70)", acc);

        // Cycle 2: 1*2 + 1*3 + 1*4 + 1*5 = 14, so total = 84
        a0=1; a1=1; a2=1; a3=1;
        b0=2; b1=3; b2=4; b3=5;

        @(negedge clk);
        en = 0;
        if (acc === 32'sd84) $display("PASS 2: acc = %0d (expected 84)", acc);
        else                 $display("FAIL 2: acc = %0d (expected 84)", acc);

        @(negedge clk);
        $finish;
    end
endmodule



