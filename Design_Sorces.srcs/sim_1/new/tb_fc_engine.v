`timescale 1ns / 1ps

module tb_fc_engine;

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


    fc_engine DUT (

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


        // Test:
        //
        // Output0 = 3×2 + 4×1 + 5
        //         = 15
        //
        // Output1 = 3×1 + 4×3 + 2
        //         = 17

        input0 = 3;
        input1 = 4;

        weight00 = 2;
        weight01 = 1;

        weight10 = 1;
        weight11 = 3;

        bias0 = 5;
        bias1 = 2;

        enable = 1;

        #10;

        enable = 0;

        #1;

        if (output0 == 15)
            $display("FC OUTPUT0 PASS: output = %d", output0);
        else
            $display("FC OUTPUT0 FAIL: output = %d", output0);

        if (output1 == 17)
            $display("FC OUTPUT1 PASS: output = %d", output1);
        else
            $display("FC OUTPUT1 FAIL: output = %d", output1);


        // Negative test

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

        // Output0 = -3×2 + 4×-1 = -10
        // Output1 = -3×-2 + 4×3 = 18

        if (output0 == -10)
            $display("FC NEGATIVE OUTPUT0 PASS: output = %d", output0);
        else
            $display("FC NEGATIVE OUTPUT0 FAIL: output = %d", output0);

        if (output1 == 18)
            $display("FC NEGATIVE OUTPUT1 PASS: output = %d", output1);
        else
            $display("FC NEGATIVE OUTPUT1 FAIL: output = %d", output1);


        $finish;

    end

endmodule