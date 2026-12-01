`timescale 1ns/ 1ps

module tb_output_buffer;

    reg clk;
    reg reset;

    reg write_enable;
    reg [3:0] write_address;
    reg signed [7:0] write_data;

    reg [3:0] read_address;
    wire signed [7:0] read_data;

    output_buffer DUT (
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

        #10;

        reset = 0;

        // Write 10
        write_enable = 1;
        write_address = 4'd0;
        write_data = 8'sd10;
        #10;

        // Write -5
        write_address = 4'd1;
        write_data = -8'sd5;
        #10;

        // Write maximum INT8
        write_address = 4'd2;
        write_data = 8'sd127;
        #10;

        // Write minimum INT8
        write_address = 4'd3;
        write_data = -8'sd128;
        #10;

        write_enable = 0;

        // Read address 0
        read_address = 4'd0;
        #2;

        if (read_data == 10)
            $display("OUTPUT BUFFER TEST 1 PASS");
        else
            $display("OUTPUT BUFFER TEST 1 FAIL: Expected 10, Got %d",
                     read_data);

        // Read address 1
        read_address = 4'd1;
        #2;

        if (read_data == -5)
            $display("OUTPUT BUFFER TEST 2 PASS");
        else
            $display("OUTPUT BUFFER TEST 2 FAIL: Expected -5, Got %d",
                     read_data);

        // Read address 2
        read_address = 4'd2;
        #2;

        if (read_data == 127)
            $display("OUTPUT BUFFER TEST 3 PASS");
        else
            $display("OUTPUT BUFFER TEST 3 FAIL: Expected 127, Got %d",
                     read_data);

        // Read address 3
        read_address = 4'd3;
        #2;

        if (read_data == -128)
            $display("OUTPUT BUFFER TEST 4 PASS");
        else
            $display("OUTPUT BUFFER TEST 4 FAIL: Expected -128, Got %d",
                     read_data);

        $display("================================");
        $display("OUTPUT BUFFER TEST COMPLETE");
        $display("================================");

        $finish;

    end

endmodule