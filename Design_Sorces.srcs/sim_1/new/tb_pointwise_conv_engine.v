`timescale 1ns / 1ps

module tb_pointwise_conv_engine;

    reg clk;
    reg reset;
    reg enable;

    reg signed [7:0] input0;
    reg signed [7:0] input1;

    reg signed [7:0] weight00;
    reg signed [7:0] weight01;

    reg signed [7:0] weight10;
    reg signed [7:0] weight11;

    reg signed [31:0] bias0;
    reg signed [31:0] bias1;

    wire signed [31:0] output0;
    wire signed [31:0] output1;

    wire done;


    pointwise_conv_engine DUT (

        .clk(clk),
        .reset(reset),
        .enable(enable),

        .input0(input0),
        .input1(input1),

        .weight00(weight00),
        .weight01(weight01),

        .weight10(weight10),
        .weight11(weight11),

        .bias0(bias0),
        .bias1(bias1),

        .output0(output0),
        .output1(output1),

        .done(done)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        enable = 0;

        input0 = 0;
        input1 = 0;

        weight00 = 0;
        weight01 = 0;
        weight10 = 0;
        weight11 = 0;

        bias0 = 0;
        bias1 = 0;


        #10;

        reset = 0;


        // Test 1
        // Output0 = 3×2 + 4×1 = 10
        // Output1 = 3×1 + 4×3 = 15

        input0 = 8'sd3;
        input1 = 8'sd4;

        weight00 = 8'sd2;
        weight01 = 8'sd1;

        weight10 = 8'sd1;
        weight11 = 8'sd3;

        bias0 = 32'sd0;
        bias1 = 32'sd0;

        enable = 1;

        #10;

        enable = 0;

        #1;

        if (output0 == 10)
            $display("POINTWISE OUTPUT0 PASS: output = %d", output0);
        else
            $display("POINTWISE OUTPUT0 FAIL: output = %d", output0);

        if (output1 == 15)
            $display("POINTWISE OUTPUT1 PASS: output = %d", output1);
        else
            $display("POINTWISE OUTPUT1 FAIL: output = %d", output1);


        // Test 2: Bias

        #10;

        bias0 = 8;
        bias1 = -5;

        enable = 1;

        #10;

        enable = 0;

        #1;

        // Output0 = 6 + 4 + 8 = 18
        // Output1 = 3 + 12 - 5 = 10

        if (output0 == 18)
            $display("POINTWISE BIAS0 PASS: output = %d", output0);
        else
            $display("POINTWISE BIAS0 FAIL: output = %d", output0);

        if (output1 == 10)
            $display("POINTWISE BIAS1 PASS: output = %d", output1);
        else
            $display("POINTWISE BIAS1 FAIL: output = %d", output1);


        // Test 3: Negative values

        #10;

        input0 = -3;
        input1 = 4;

        weight00 = 2;
        weight01 = -1;

        weight10 = -2;
        weight11 = 3;

        bias0 = 0;
        bias1 = 0;

        enable = 1;

        #10;

        enable = 0;

        #1;

        // Output0 = (-3×2) + (4×-1)
        //         = -6 - 4
        //         = -10

        // Output1 = (-3×-2) + (4×3)
        //         = 6 + 12
        //         = 18

        if (output0 == -10)
            $display("POINTWISE NEGATIVE OUTPUT0 PASS: output = %d", output0);
        else
            $display("POINTWISE NEGATIVE OUTPUT0 FAIL: output = %d", output0);

        if (output1 == 18)
            $display("POINTWISE NEGATIVE OUTPUT1 PASS: output = %d", output1);
        else
            $display("POINTWISE NEGATIVE OUTPUT1 FAIL: output = %d", output1);


        #10;

        $finish;

    end

endmodule