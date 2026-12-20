`timescale 1ns / 1ps

module tb_accel_top;
    localparam NUM_TESTS = 100;
    localparam CYCLES    = 4;

    reg clk = 0, rst = 1, en = 0;
    reg signed [7:0] a0=0, a1=0, a2=0, a3=0;
    reg signed [7:0] b0=0, b1=0, b2=0, b3=0;
    wire signed [31:0] acc;
    wire signed [7:0]  out_val;

    accel_top uut (
        .clk(clk), .rst(rst), .en(en),
        .a0(a0), .a1(a1), .a2(a2), .a3(a3),
        .b0(b0), .b1(b1), .b2(b2), .b3(b3),
        .acc(acc), .out_val(out_val)
    );

    always #5 clk = ~clk;

    reg [7:0] inputs   [0:NUM_TESTS*CYCLES*8-1];
    reg [7:0] expected [0:NUM_TESTS-1];

    integer t, c, base, errors;

    initial begin
        $readmemh("D:/edge_ai_project/inputs.mem",   inputs);
        $readmemh("D:/edge_ai_project/expected.mem", expected);
        errors = 0;

        for (t = 0; t < NUM_TESTS; t = t + 1) begin
            // reset the accumulator
            @(negedge clk); rst = 1; en = 0;
            @(negedge clk); rst = 0;

            // feed CYCLES groups of 4 pairs
            for (c = 0; c < CYCLES; c = c + 1) begin
                base = (t*CYCLES + c) * 8;
                a0 = inputs[base+0]; a1 = inputs[base+1];
                a2 = inputs[base+2]; a3 = inputs[base+3];
                b0 = inputs[base+4]; b1 = inputs[base+5];
                b2 = inputs[base+6]; b3 = inputs[base+7];
                en = 1;
                @(negedge clk);
            end
            en = 0;
            #1;

            if (out_val !== expected[t]) begin
                errors = errors + 1;
                $display("FAIL test %0d: got %0d, expected %0d", t, out_val, expected[t]);
            end
        end

        if (errors == 0)
            $display("ALL %0d TESTS PASSED", NUM_TESTS);
        else
            $display("%0d of %0d TESTS FAILED", errors, NUM_TESTS);
        $finish;
    end
endmodule
