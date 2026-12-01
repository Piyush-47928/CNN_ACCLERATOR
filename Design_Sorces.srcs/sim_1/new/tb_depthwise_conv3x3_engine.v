`timescale 1ns / 1ps

module tb_depthwise_conv3x3_engine;

    reg clk;
    reg reset;
    reg enable;

    reg signed [71:0] input0_data;
    reg signed [71:0] input1_data;

    reg signed [71:0] weight0_data;
    reg signed [71:0] weight1_data;

    reg signed [31:0] bias0;
    reg signed [31:0] bias1;

    wire signed [31:0] output0_data;
    wire signed [31:0] output1_data;

    wire done;


    // =========================================================
    // DUT
    // =========================================================

    depthwise_conv3x3_engine DUT (

        .clk(clk),
        .reset(reset),
        .enable(enable),

        .input0_data(input0_data),
        .input1_data(input1_data),

        .weight0_data(weight0_data),
        .weight1_data(weight1_data),

        .bias0(bias0),
        .bias1(bias1),

        .output0_data(output0_data),
        .output1_data(output1_data),

        .done(done)
    );


    // =========================================================
    // CLOCK
    // =========================================================

    always #5 clk = ~clk;


    // =========================================================
    // TEST
    // =========================================================

    initial begin

        clk = 1'b0;
        reset = 1'b1;
        enable = 1'b0;

        input0_data = 72'd0;
        input1_data = 72'd0;

        weight0_data = 72'd0;
        weight1_data = 72'd0;

        bias0 = 32'sd0;
        bias1 = 32'sd0;


        // =====================================================
        // RESET
        // =====================================================

        #10;

        reset = 1'b0;


        // =====================================================
        // CHANNEL 0
        //
        // Input:
        // 1 2 3
        // 4 5 6
        // 7 8 9
        //
        // Weight = all 1
        //
        // Expected = 45
        // =====================================================

        input0_data[7:0]   = 8'sd1;
        input0_data[15:8]  = 8'sd2;
        input0_data[23:16] = 8'sd3;
        input0_data[31:24] = 8'sd4;
        input0_data[39:32] = 8'sd5;
        input0_data[47:40] = 8'sd6;
        input0_data[55:48] = 8'sd7;
        input0_data[63:56] = 8'sd8;
        input0_data[71:64] = 8'sd9;

        weight0_data[7:0]   = 8'sd1;
        weight0_data[15:8]  = 8'sd1;
        weight0_data[23:16] = 8'sd1;
        weight0_data[31:24] = 8'sd1;
        weight0_data[39:32] = 8'sd1;
        weight0_data[47:40] = 8'sd1;
        weight0_data[55:48] = 8'sd1;
        weight0_data[63:56] = 8'sd1;
        weight0_data[71:64] = 8'sd1;


        // =====================================================
        // CHANNEL 1
        //
        // Input = all 2
        // Weight = all 3
        //
        // 9 × 2 × 3 = 54
        // =====================================================

        input1_data[7:0]   = 8'sd2;
        input1_data[15:8]  = 8'sd2;
        input1_data[23:16] = 8'sd2;
        input1_data[31:24] = 8'sd2;
        input1_data[39:32] = 8'sd2;
        input1_data[47:40] = 8'sd2;
        input1_data[55:48] = 8'sd2;
        input1_data[63:56] = 8'sd2;
        input1_data[71:64] = 8'sd2;

        weight1_data[7:0]   = 8'sd3;
        weight1_data[15:8]  = 8'sd3;
        weight1_data[23:16] = 8'sd3;
        weight1_data[31:24] = 8'sd3;
        weight1_data[39:32] = 8'sd3;
        weight1_data[47:40] = 8'sd3;
        weight1_data[55:48] = 8'sd3;
        weight1_data[63:56] = 8'sd3;
        weight1_data[71:64] = 8'sd3;


        // =====================================================
        // TEST 1
        // =====================================================

        @(negedge clk);

        enable = 1'b1;

        @(negedge clk);

        enable = 1'b0;

        wait(done == 1'b1);


        if (output0_data == 32'sd45)
            $display("DEPTHWISE CHANNEL 0 PASS: output = %d",
                     output0_data);
        else
            $display("DEPTHWISE CHANNEL 0 FAIL: expected = 45, got = %d",
                     output0_data);


        if (output1_data == 32'sd54)
            $display("DEPTHWISE CHANNEL 1 PASS: output = %d",
                     output1_data);
        else
            $display("DEPTHWISE CHANNEL 1 FAIL: expected = 54, got = %d",
                     output1_data);


        // =====================================================
        // TEST 2
        //
        // Bias0 = 10
        // Bias1 = -5
        //
        // Expected:
        // Output0 = 45 + 10 = 55
        // Output1 = 54 - 5  = 49
        // =====================================================

        bias0 = 32'sd10;
        bias1 = -32'sd5;


        @(negedge clk);

        enable = 1'b1;

        @(negedge clk);

        enable = 1'b0;

        wait(done == 1'b1);


        if (output0_data == 32'sd55)
            $display("DEPTHWISE BIAS0 PASS: output = %d",
                     output0_data);
        else
            $display("DEPTHWISE BIAS0 FAIL: expected = 55, got = %d",
                     output0_data);


        if (output1_data == 32'sd49)
            $display("DEPTHWISE BIAS1 PASS: output = %d",
                     output1_data);
        else
            $display("DEPTHWISE BIAS1 FAIL: expected = 49, got = %d",
                     output1_data);


        #10;

        $finish;

    end

endmodule