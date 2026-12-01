`timescale 1ns / 1ps

module tb_conv3x3_python_compare;

    reg clk;
    reg reset;
    reg enable;

    reg signed [71:0] input_data;
    reg signed [71:0] weight_data;
    reg signed [31:0] bias;

    wire signed [31:0] output_data;
    wire done;

    integer pass_count;
    integer fail_count;


    conv3x3_engine DUT (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .input_data(input_data),
        .weight_data(weight_data),
        .bias(bias),
        .output_data(output_data),
        .done(done)
    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        enable = 0;

        input_data = 72'd0;
        weight_data = 72'd0;
        bias = 32'd0;

        pass_count = 0;
        fail_count = 0;

        #20;

        reset = 0;

        // =================================================
        // TEST 1
        // 1+2+3+4+5+6+7+8+9 + 10 = 55
        // =================================================

        input_data  = 72'h090807060504030201;
        weight_data = 72'h010101010101010101;
        bias = 32'sd10;

        #10;

        enable = 1;

        #10;

        enable = 0;

        #10;

        $display("TEST 1 ACTUAL = %0d", output_data);

        if (output_data === 32'sd55) begin
            $display("TEST 1 PASS");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 1 FAIL");
            fail_count = fail_count + 1;
        end


        // =================================================
        // TEST 2
        //
        // Inputs:
        // 1 1 1 1 1 1 1 1 1
        //
        // Weights:
        // -1 -1 -1 -1 -1 -1 0 0 0
        //
        // Result = -6
        // =================================================

        input_data  = 72'h010101010101010101;

        weight_data = 72'h000000FFFFFFFFFFFF;

        bias = 32'sd0;

        #10;

        enable = 1;

        #10;

        enable = 0;

        #10;

        $display("TEST 2 INPUT  = %h", input_data);
        $display("TEST 2 WEIGHT = %h", weight_data);
        $display("TEST 2 ACTUAL = %0d", output_data);

        if (output_data === -32'sd6) begin
            $display("TEST 2 PASS");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 2 FAIL: EXPECTED=-6 ACTUAL=%0d", output_data);
            fail_count = fail_count + 1;
        end


        // =================================================
        // FINAL RESULT
        // =================================================

        $display("--------------------------------------");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);
        $display("--------------------------------------");

        if (fail_count == 0)
            $display("PYTHON <-> VERILOG CONV3x3: PASS");
        else
            $display("PYTHON <-> VERILOG CONV3x3: FAIL");

        $finish;

    end

endmodule