`timescale 1ns / 1ps

module tb_maxpool12X2_engine;

    reg signed [7:0] input0;
    reg signed [7:0] input1;
    reg signed [7:0] input2;
    reg signed [7:0] input3;

    wire signed [7:0] output_data;


    maxpool2x2_engine DUT (

        .input0(input0),
        .input1(input1),
        .input2(input2),
        .input3(input3),

        .output_data(output_data)

    );


    initial begin

        // Test 1
        input0 = 4;
        input1 = 7;
        input2 = 2;
        input3 = 5;

        #10;

        if (output_data == 7)
            $display("MAXPOOL TEST 1 PASS: output = %d", output_data);
        else
            $display("MAXPOOL TEST 1 FAIL: output = %d", output_data);


        // Test 2
        input0 = -5;
        input1 = -2;
        input2 = -10;
        input3 = -3;

        #10;

        if (output_data == -2)
            $display("MAXPOOL TEST 2 PASS: output = %d", output_data);
        else
            $display("MAXPOOL TEST 2 FAIL: output = %d", output_data);


        // Test 3
        input0 = 127;
        input1 = 20;
        input2 = -50;
        input3 = 10;

        #10;

        if (output_data == 127)
            $display("MAXPOOL TEST 3 PASS: output = %d", output_data);
        else
            $display("MAXPOOL TEST 3 FAIL: output = %d", output_data);


        // Test 4
        input0 = -128;
        input1 = -100;
        input2 = -120;
        input3 = -110;

        #10;

        if (output_data == -100)
            $display("MAXPOOL TEST 4 PASS: output = %d", output_data);
        else
            $display("MAXPOOL TEST 4 FAIL: output = %d", output_data);


        $finish;

    end

endmodule