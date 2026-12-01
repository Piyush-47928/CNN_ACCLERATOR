`timescale 1ns / 1ps

module tb_conv3x3_engine;

    reg clk;
    reg reset;
    reg enable;

    reg signed [71:0] input_data;
    reg signed [71:0] weight_data;

    reg signed [31:0] bias;

    wire signed [31:0] output_data;
    wire done;


    // =========================================================
    // DUT
    // =========================================================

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


    // =========================================================
    // CLOCK
    // 10 ns clock period
    // =========================================================

    always #5 clk = ~clk;


    // =========================================================
    // TEST
    // =========================================================

    initial begin

        // Initial values
        clk         = 1'b0;
        reset       = 1'b1;
        enable      = 1'b0;
        input_data  = 72'd0;
        weight_data = 72'd0;
        bias        = 32'sd0;


        // -----------------------------------------------------
        // RESET
        // -----------------------------------------------------

        #10;

        reset = 1'b0;


        // -----------------------------------------------------
        // TEST 1
        //
        // Input  = 1,2,3,4,5,6,7,8,9
        // Weight = 1,1,1,1,1,1,1,1,1
        // Bias   = 0
        //
        // Expected:
        // 1+2+3+4+5+6+7+8+9 = 45
        // -----------------------------------------------------

        input_data[7:0]   = 8'sd1;
        input_data[15:8]  = 8'sd2;
        input_data[23:16] = 8'sd3;
        input_data[31:24] = 8'sd4;
        input_data[39:32] = 8'sd5;
        input_data[47:40] = 8'sd6;
        input_data[55:48] = 8'sd7;
        input_data[63:56] = 8'sd8;
        input_data[71:64] = 8'sd9;

        weight_data[7:0]   = 8'sd1;
        weight_data[15:8]  = 8'sd1;
        weight_data[23:16] = 8'sd1;
        weight_data[31:24] = 8'sd1;
        weight_data[39:32] = 8'sd1;
        weight_data[47:40] = 8'sd1;
        weight_data[55:48] = 8'sd1;
        weight_data[63:56] = 8'sd1;
        weight_data[71:64] = 8'sd1;

        bias = 32'sd0;


        // Apply enable for one clock
        @(negedge clk);
        enable = 1'b1;

        @(negedge clk);
        enable = 1'b0;


        // Wait for operation to complete
        wait(done == 1'b1);


        if (output_data == 32'sd45)
            $display("3X3 CONV PASS: output = %d", output_data);
        else
            $display("3X3 CONV FAIL: expected = 45, got = %d",
                     output_data);


        // -----------------------------------------------------
        // TEST 2
        //
        // Same convolution
        // Bias = 10
        //
        // Expected:
        // 45 + 10 = 55
        // -----------------------------------------------------

        bias = 32'sd10;


        @(negedge clk);
        enable = 1'b1;

        @(negedge clk);
        enable = 1'b0;


        wait(done == 1'b1);


        if (output_data == 32'sd55)
            $display("BIAS PASS: output = %d", output_data);
        else
            $display("BIAS FAIL: expected = 55, got = %d",
                     output_data);


        // -----------------------------------------------------
        // END
        // -----------------------------------------------------

        #10;

        $finish;

    end

endmodule