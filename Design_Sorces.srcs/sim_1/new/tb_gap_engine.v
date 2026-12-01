`timescale 1ns/ 1ps

module tb_gap_engine;

    reg clk;
    reg reset;
    reg enable;

    reg signed [7:0] input0;
    reg signed [7:0] input1;
    reg signed [7:0] input2;
    reg signed [7:0] input3;

    wire signed [31:0] output_data;
    wire done;


    gap_engine DUT (

        .clk(clk),
        .reset(reset),
        .enable(enable),

        .input0(input0),
        .input1(input1),
        .input2(input2),
        .input3(input3),

        .output_data(output_data),
        .done(done)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        enable = 0;

        input0 = 0;
        input1 = 0;
        input2 = 0;
        input3 = 0;

        #10;

        reset = 0;


        // Test 1
        // (1 + 2 + 3 + 4) / 4 = 2

        input0 = 1;
        input1 = 2;
        input2 = 3;
        input3 = 4;

        enable = 1;

        #10;

        enable = 0;

        #1;

        if (output_data == 2)
            $display("GAP TEST 1 PASS: output = %d", output_data);
        else
            $display("GAP TEST 1 FAIL: output = %d", output_data);


        // Test 2
        // (10 + 20 + 30 + 40) / 4 = 25

        #10;

        input0 = 10;
        input1 = 20;
        input2 = 30;
        input3 = 40;

        enable = 1;

        #10;

        enable = 0;

        #1;

        if (output_data == 25)
            $display("GAP TEST 2 PASS: output = %d", output_data);
        else
            $display("GAP TEST 2 FAIL: output = %d", output_data);


        // Test 3
        // (-10 + 10 - 20 + 20) / 4 = 0

        #10;

        input0 = -10;
        input1 = 10;
        input2 = -20;
        input3 = 20;

        enable = 1;

        #10;

        enable = 0;

        #1;

        if (output_data == 0)
            $display("GAP TEST 3 PASS: output = %d", output_data);
        else
            $display("GAP TEST 3 FAIL: output = %d", output_data);


        // Test 4
        // (-4 - 8 - 12 - 16) / 4 = -10

        #10;

        input0 = -4;
        input1 = -8;
        input2 = -12;
        input3 = -16;

        enable = 1;

        #10;

        enable = 0;

        #1;

        if (output_data == -10)
            $display("GAP TEST 4 PASS: output = %d", output_data);
        else
            $display("GAP TEST 4 FAIL: output = %d", output_data);


        $finish;

    end

endmodule