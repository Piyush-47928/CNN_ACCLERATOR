`timescale 1ns/ 1ps

module tb_accumulator_buffer();

    reg clk;
    reg reset;
    reg write_enable;

    reg [3:0] write_address;
    reg signed [31:0] write_data;

    reg [3:0] read_address;
    wire signed [31:0] read_data;

    accumulator_buffer DUT (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .write_address(write_address),
        .write_data(write_data),
        .read_address(read_address),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        write_enable = 0;
        write_address = 0;
        write_data = 0;
        read_address = 0;

        #12;

        reset = 0;

        // Accumulator 0
        write_enable = 1;
        write_address = 4'd0;
        write_data = 32'sd1000;

        #10;

        // Accumulator 1
        write_address = 4'd1;
        write_data = -32'sd500;

        #10;

        // Accumulator 2
        write_address = 4'd2;
        write_data = 32'sd16129;

        #10;

        // Accumulator 3
        write_address = 4'd3;
        write_data = -32'sd16129;

        #10;

        // Large positive value
        write_address = 4'd4;
        write_data = 32'sd1000000;

        #10;

        // Large negative value
        write_address = 4'd5;
        write_data = -32'sd1000000;

        #10;

        write_enable = 0;

        // Read accumulator 0
        read_address = 4'd0;
        #2;

        if (read_data == 1000)
            $display("ACCUMULATOR 0 PASS");
        else
            $display("ACCUMULATOR 0 FAIL: %0d", read_data);

        // Read accumulator 1
        read_address = 4'd1;
        #2;

        if (read_data == -500)
            $display("ACCUMULATOR 1 PASS");
        else
            $display("ACCUMULATOR 1 FAIL: %0d", read_data);

        // Read accumulator 2
        read_address = 4'd2;
        #2;

        if (read_data == 16129)
            $display("ACCUMULATOR 2 PASS");
        else
            $display("ACCUMULATOR 2 FAIL: %0d", read_data);

        // Read accumulator 3
        read_address = 4'd3;
        #2;

        if (read_data == -16129)
            $display("ACCUMULATOR 3 PASS");
        else
            $display("ACCUMULATOR 3 FAIL: %0d", read_data);

        // Read accumulator 4
        read_address = 4'd4;
        #2;

        if (read_data == 1000000)
            $display("ACCUMULATOR 4 PASS");
        else
            $display("ACCUMULATOR 4 FAIL: %0d", read_data);

        // Read accumulator 5
        read_address = 4'd5;
        #2;

        if (read_data == -1000000)
            $display("ACCUMULATOR 5 PASS");
        else
            $display("ACCUMULATOR 5 FAIL: %0d", read_data);

        $display("--------------------------------------");
        $display("ACCUMULATOR BUFFER TEST COMPLETE");
        $display("--------------------------------------");

        #10;
        $finish;

    end

endmodule