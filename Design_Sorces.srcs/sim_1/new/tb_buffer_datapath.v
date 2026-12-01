`timescale 1ns / 1ps

module tb_buffer_datapath;

    reg clk;
    reg reset;

    reg load_enable;

    reg [3:0] activation_address;
    reg [3:0] weight_address;

    reg signed [7:0] activation_data;
    reg signed [7:0] weight_data;

    reg [3:0] accumulator_read_address;
    reg [3:0] accumulator_write_address;

    reg accumulator_write_enable;

    reg [3:0] output_write_address;
    reg output_write_enable;

    reg [3:0] output_read_address;

    wire signed [31:0] accumulator_read_data;
    wire signed [7:0] output_read_data;


    buffer_datapath DUT (

        .clk(clk),
        .reset(reset),

        .load_enable(load_enable),

        .activation_address(activation_address),
        .weight_address(weight_address),

        .activation_data(activation_data),
        .weight_data(weight_data),

        .accumulator_read_address(accumulator_read_address),
        .accumulator_write_address(accumulator_write_address),

        .accumulator_write_enable(accumulator_write_enable),

        .output_write_address(output_write_address),
        .output_write_enable(output_write_enable),

        .output_read_address(output_read_address),

        .accumulator_read_data(accumulator_read_data),
        .output_read_data(output_read_data)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;

        reset = 1;

        load_enable = 0;

        activation_address = 0;
        weight_address = 0;

        activation_data = 0;
        weight_data = 0;

        accumulator_read_address = 0;
        accumulator_write_address = 0;

        accumulator_write_enable = 0;

        output_write_address = 0;
        output_write_enable = 0;

        output_read_address = 0;


        /*
         * Reset
         */

        #10;

        reset = 0;


        /*
         * Load activation = 5
         * Load weight = 3
         */

        load_enable = 1;

        activation_address = 4'd0;
        activation_data = 8'sd5;

        weight_address = 4'd0;
        weight_data = 8'sd3;

        #10;

        load_enable = 0;


        /*
         * Store MAC result in accumulator buffer.
         *
         * 5 × 3 = 15
         */

        accumulator_write_address = 4'd0;
        accumulator_write_enable = 1;

        #10;

        accumulator_write_enable = 0;


        /*
         * Read accumulator.
         */

        accumulator_read_address = 4'd0;

        #2;

        if (accumulator_read_data == 15)

            $display("ACCUMULATOR RESULT PASS");

        else

            $display(
                "ACCUMULATOR RESULT FAIL: Expected 15, Got %d",
                accumulator_read_data
            );


        /*
         * Store result in output buffer.
         */

        output_write_address = 4'd0;
        output_write_enable = 1;

        #10;

        output_write_enable = 0;


        /*
         * Read output buffer.
         */

        output_read_address = 4'd0;

        #2;

        if (output_read_data == 15)

            $display("OUTPUT BUFFER RESULT PASS");

        else

            $display(
                "OUTPUT BUFFER RESULT FAIL: Expected 15, Got %d",
                output_read_data
            );


        /*
         * Final result.
         */

        $display("==============================");
        $display("MEMORY DATAPATH TEST COMPLETE");
        $display("==============================");

        $finish;

    end

endmodule