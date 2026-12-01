`timescale 1ns / 1ps

module tb_relu_engine;

    reg signed [7:0] input_data;
    wire signed [7:0] output_data;

    relu_engine DUT (
        .input_data(input_data),
        .output_data(output_data)
    );

    initial begin

        // Positive value
        input_data = 8'sd25;
        #10;

        if (output_data == 25)
            $display("RELU POSITIVE PASS: output = %d", output_data);
        else
            $display("RELU POSITIVE FAIL: output = %d", output_data);


        // Zero
        input_data = 8'sd0;
        #10;

        if (output_data == 0)
            $display("RELU ZERO PASS: output = %d", output_data);
        else
            $display("RELU ZERO FAIL: output = %d", output_data);


        // Negative value
        input_data = -8'sd10;
        #10;

        if (output_data == 0)
            $display("RELU NEGATIVE PASS: output = %d", output_data);
        else
            $display("RELU NEGATIVE FAIL: output = %d", output_data);


        // Maximum positive INT8
        input_data = 8'sd127;
        #10;

        if (output_data == 127)
            $display("RELU MAX PASS: output = %d", output_data);
        else
            $display("RELU MAX FAIL: output = %d", output_data);


        // Minimum negative INT8
        input_data = -8'sd128;
        #10;

        if (output_data == 0)
            $display("RELU MIN PASS: output = %d", output_data);
        else
            $display("RELU MIN FAIL: output = %d", output_data);


        $finish;

    end

endmodule