`timescale 1ns / 1ps

module tb_conv3x3_multi_channel_engine;

    reg clk;
    reg reset;
    reg enable;

    reg signed [71:0] input0_data;
    reg signed [71:0] input1_data;

    reg signed [71:0] weight0_data;
    reg signed [71:0] weight1_data;

    reg signed [31:0] bias;

    wire signed [31:0] output_data;
    wire done;


    // =========================================================
    // DUT
    // =========================================================

    conv3x3_multi_channel_engine DUT (
        .clk(clk),
        .reset(reset),
        .enable(enable),

        .input0_data(input0_data),
        .input1_data(input1_data),

        .weight0_data(weight0_data),
        .weight1_data(weight1_data),

        .bias(bias),

        .output_data(output_data),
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

        bias = 32'sd0;


        // =====================================================
        // RESET
        // =====================================================

        #10;

        reset = 1'b0;


        // =====================================================
        // CHANNEL 0
        //
        // 1 2 3
        // 4 5 6
        // 7 8 9
        //
        // Weight = all 1
        //
        // Result = 45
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
        // Input = all 1
        // Weight = all 2
        //
        // Result = 18
        // =====================================================

        input1_data[7:0]   = 8'sd1;
        input1_data[15:8]  = 8'sd1;
        input1_data[23:16] = 8'sd1;
        input1_data[31:24] = 8'sd1;
        input1_data[39:32] = 8'sd1;
        input1_data[47:40] = 8'sd1;
        input1_data[55:48] = 8'sd1;
        input1_data[63:56] = 8'sd1;
        input1_data[71:64] = 8'sd1;


        weight1_data[7:0]   = 8'sd2;
        weight1_data[15:8]  = 8'sd2;
        weight1_data[23:16] = 8'sd2;
        weight1_data[31:24] = 8'sd2;
        weight1_data[39:32] = 8'sd2;
        weight1_data[47:40] = 8'sd2;
        weight1_data[55:48] = 8'sd2;
        weight1_data[63:56] = 8'sd2;
        weight1_data[71:64] = 8'sd2;


        // =====================================================
        // TEST 1
        // =====================================================

        bias = 32'sd0;

        @(negedge clk);
        enable = 1'b1;

        @(negedge clk);
        enable = 1'b0;

        wait(done == 1'b1);

        if (output_data == 32'sd63)
            $display("MULTI-CHANNEL CONV PASS: output = %d",
                     output_data);
        else
            $display("MULTI-CHANNEL CONV FAIL: expected = 63, got = %d",
                     output_data);


        // =====================================================
        // TEST 2
        // Bias = 10
        //
        // Expected = 63 + 10 = 73
        // =====================================================

        bias = 32'sd10;

        @(negedge clk);
        enable = 1'b1;

        @(negedge clk);
        enable = 1'b0;

        wait(done == 1'b1);

        if (output_data == 32'sd73)
            $display("MULTI-CHANNEL BIAS PASS: output = %d",
                     output_data);
        else
            $display("MULTI-CHANNEL BIAS FAIL: expected = 73, got = %d",
                     output_data);


        // =====================================================
        // END
        // =====================================================

        #10;

        $finish;

    end

endmodule