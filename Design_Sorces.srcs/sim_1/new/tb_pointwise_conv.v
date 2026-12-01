`timescale 1ns / 1ps

module tb_pointwise_conv();

    reg signed [7:0] input_channel0;
    reg signed [7:0] input_channel1;

    reg signed [7:0] weight00;
    reg signed [7:0] weight01;

    reg signed [7:0] weight10;
    reg signed [7:0] weight11;

    reg signed [31:0] bias0;
    reg signed [31:0] bias1;

    wire signed [31:0] result0;
    wire signed [31:0] result1;


    // DUT
    pointwise_conv DUT (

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


    initial begin

        // ==================================================
        // Initial values
        // ==================================================

        input_channel0 = 0;
        input_channel1 = 0;

        weight00 = 0;
        weight01 = 0;

        weight10 = 0;
        weight11 = 0;

        bias0 = 0;
        bias1 = 0;


        // ==================================================
        // TEST 1
        // Positive values
        //
        // result0 = 1*3 + 2*4 = 11
        // result1 = 1*5 + 2*6 = 17
        // ==================================================

        input_channel0 = 1;
        input_channel1 = 2;

        weight00 = 3;
        weight01 = 4;

        weight10 = 5;
        weight11 = 6;

        bias0 = 0;
        bias1 = 0;

        #10;

        if ((result0 == 11) && (result1 == 17))
            $display("TEST 1 PASS: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));
        else
            $display("TEST 1 FAIL: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));


        // ==================================================
        // TEST 2
        // Bias
        //
        // result0 = 11 + 10 = 21
        // result1 = 17 - 5  = 12
        // ==================================================

        bias0 = 10;
        bias1 = -5;

        #10;

        if ((result0 == 21) && (result1 == 12))
            $display("TEST 2 PASS: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));
        else
            $display("TEST 2 FAIL: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));


        // ==================================================
        // TEST 3
        // Negative values
        //
        // result0 = (-5)*4 + 3*(-2)
        //         = -20 - 6
        //         = -26
        //
        // result1 = (-5)*3 + 3*(-4)
        //         = -15 - 12
        //         = -27
        // ==================================================

        input_channel0 = -5;
        input_channel1 = 3;

        weight00 = 4;
        weight01 = -2;

        weight10 = 3;
        weight11 = -4;

        bias0 = 0;
        bias1 = 0;

        #10;

        if ((result0 == -26) && (result1 == -27))
            $display("TEST 3 PASS: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));
        else
            $display("TEST 3 FAIL: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));


        // ==================================================
        // TEST 4
        // Zero input
        // ==================================================

        input_channel0 = 0;
        input_channel1 = 0;

        weight00 = 127;
        weight01 = -128;

        weight10 = 50;
        weight11 = -50;

        bias0 = 25;
        bias1 = -15;

        #10;

        // Since both inputs are zero:
        // result0 = 25
        // result1 = -15

        if ((result0 == 25) && (result1 == -15))
            $display("TEST 4 PASS: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));
        else
            $display("TEST 4 FAIL: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));


        // ==================================================
        // TEST 5
        // Boundary multiplication
        // ==================================================

        input_channel0 = 127;
        input_channel1 = 127;

        weight00 = 127;
        weight01 = 127;

        weight10 = -128;
        weight11 = -128;

        bias0 = 0;
        bias1 = 0;

        #10;

        // result0 = 127*127 + 127*127
        //         = 32258
        //
        // result1 = 127*(-128) + 127*(-128)
        //         = -32512

        if ((result0 == 32258) && (result1 == -32512))
            $display("TEST 5 PASS: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));
        else
            $display("TEST 5 FAIL: result0 = %0d, result1 = %0d",
                     $signed(result0), $signed(result1));


        // ==================================================
        // COMPLETE
        // ==================================================

        $display("================================");
        $display("POINTWISE CONVOLUTION TEST COMPLETE");
        $display("================================");

        $finish;

    end

endmodule