`timescale 1ns / 1ps

module tb_conv3X3_multi_output;

    reg signed [71:0] input_channel0;
    reg signed [71:0] input_channel1;

    reg signed [71:0] weight00;
    reg signed [71:0] weight01;
    reg signed [71:0] weight10;
    reg signed [71:0] weight11;

    reg signed [31:0] bias0;
    reg signed [31:0] bias1;

    wire signed [31:0] result0;
    wire signed [31:0] result1;

    conv3X3_multi_output DUT (
        .input_channel0(input_channel0),
        .input_channel1(input_channel1),

        .weight00(weight00),
        .weight01(weight01),
        .weight10(weight10),
        .weight11(weight11),

        .bias0(bias0),
        .bias1(bias1),

        .result0(result0),
        .result1(result1)
    );

    integer i;

    initial begin

        // Initialize
        input_channel0 = 0;
        input_channel1 = 0;

        weight00 = 0;
        weight01 = 0;
        weight10 = 0;
        weight11 = 0;

        bias0 = 0;
        bias1 = 0;

        // ==========================================
        // TEST 1
        // All inputs = 1
        // All weights = 1
        // bias0 = 10
        // bias1 = 20
        //
        // Each output:
        // 9 + 9 + bias
        //
        // Expected:
        // result0 = 28
        // result1 = 38
        // ==========================================

        for (i = 0; i < 9; i = i + 1) begin

            input_channel0[i*8 +: 8] = 1;
            input_channel1[i*8 +: 8] = 1;

            weight00[i*8 +: 8] = 1;
            weight01[i*8 +: 8] = 1;

            weight10[i*8 +: 8] = 1;
            weight11[i*8 +: 8] = 1;

        end

        bias0 = 10;
        bias1 = 20;

        #10;

        if (result0 == 28 && result1 == 38)
            $display("TEST 1 PASS: Result0 = %0d, Result1 = %0d",
                     result0, result1);
        else
            $display("TEST 1 FAIL: Expected = 28, 38 | Got = %0d, %0d",
                     result0, result1);


        // ==========================================
        // TEST 2
        // Negative inputs
        //
        // Channel 0 = -1
        // Channel 1 = 2
        // All weights = 1
        // Biases = 0
        //
        // Expected:
        // Output 0 = -9 + 18 = 9
        // Output 1 = -9 + 18 = 9
        // ==========================================

        for (i = 0; i < 9; i = i + 1) begin

            input_channel0[i*8 +: 8] = -1;
            input_channel1[i*8 +: 8] = 2;

            weight00[i*8 +: 8] = 1;
            weight01[i*8 +: 8] = 1;

            weight10[i*8 +: 8] = 1;
            weight11[i*8 +: 8] = 1;

        end

        bias0 = 0;
        bias1 = 0;

        #10;

        if (result0 == 9 && result1 == 9)
            $display("TEST 2 PASS: Result0 = %0d, Result1 = %0d",
                     result0, result1);
        else
            $display("TEST 2 FAIL: Expected = 9, 9 | Got = %0d, %0d",
                     result0, result1);


        // ==========================================
        // TEST 3
        // Different weights for each output channel
        //
        // Input channels = all 1
        //
        // Output 0:
        // weight00 = 1
        // weight01 = 2
        // bias0 = 0
        //
        // Expected = 9 + 18 = 27
        //
        // Output 1:
        // weight10 = 3
        // weight11 = 4
        // bias1 = 0
        //
        // Expected = 27 + 36 = 63
        // ==========================================

        for (i = 0; i < 9; i = i + 1) begin

            input_channel0[i*8 +: 8] = 1;
            input_channel1[i*8 +: 8] = 1;

            weight00[i*8 +: 8] = 1;
            weight01[i*8 +: 8] = 2;

            weight10[i*8 +: 8] = 3;
            weight11[i*8 +: 8] = 4;

        end

        bias0 = 0;
        bias1 = 0;

        #10;

        if (result0 == 27 && result1 == 63)
            $display("TEST 3 PASS: Result0 = %0d, Result1 = %0d",
                     result0, result1);
        else
            $display("TEST 3 FAIL: Expected = 27, 63 | Got = %0d, %0d",
                     result0, result1);


        // ==========================================
        // TEST 4
        // Different weights + bias
        //
        // Expected:
        // Output 0 = 27 + 10 = 37
        // Output 1 = 63 + 20 = 83
        // ==========================================

        bias0 = 10;
        bias1 = 20;

        #10;

        if (result0 == 37 && result1 == 83)
            $display("TEST 4 PASS: Result0 = %0d, Result1 = %0d",
                     result0, result1);
        else
            $display("TEST 4 FAIL: Expected = 37, 83 | Got = %0d, %0d",
                     result0, result1);


        // ==========================================
        // TEST COMPLETE
        // ==========================================

        $display("========================================");
        $display("2 INPUT / 2 OUTPUT CONVOLUTION COMPLETE");
        $display("========================================");

        $finish;

    end

endmodule