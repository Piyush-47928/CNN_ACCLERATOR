`timescale 1ns/ 1ps

module tb_weight_buffer;

    reg clk;
    reg reset;
    reg write_enable;

    reg [3:0] write_address;
    reg signed [7:0] write_data;

    reg [3:0] read_address;
    wire signed [7:0] read_data;

    weight_buffer DUT (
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

        // Weight 0
        write_enable = 1;
        write_address = 4'd0;
        write_data = 8'sd3;

        #10;

        // Weight 1
        write_address = 4'd1;
        write_data = -8'sd4;

        #10;

        // Weight 2
        write_address = 4'd2;
        write_data = 8'sd127;

        #10;

        // Weight 3
        write_address = 4'd3;
        write_data = -8'sd128;

        #10;

        write_enable = 0;

        // Read weight 0
        read_address = 4'd0;
        #2;

        if (read_data == 3)
            $display("WEIGHT 0 PASS");
        else
            $display("WEIGHT 0 FAIL: %0d", read_data);

        // Read weight 1
        read_address = 4'd1;
        #2;

        if (read_data == -4)
            $display("WEIGHT 1 PASS");
        else
            $display("WEIGHT 1 FAIL: %0d", read_data);

        // Read weight 2
        read_address = 4'd2;
        #2;

        if (read_data == 127)
            $display("WEIGHT 2 PASS");
        else
            $display("WEIGHT 2 FAIL: %0d", read_data);

        // Read weight 3
        read_address = 4'd3;
        #2;

        if (read_data == -128)
            $display("WEIGHT 3 PASS");
        else
            $display("WEIGHT 3 FAIL: %0d", read_data);

        $display("--------------------------------");
        $display("WEIGHT BUFFER TEST COMPLETE");
        $display("--------------------------------");

        #10;
        $finish;

    end

endmodule