`timescale 1ns / 1ps

module tb_packed_buffer128;

    reg clk;
    reg reset;

    reg write_enable;
    reg [3:0] write_address;
    reg [127:0] write_data;

    reg [3:0] read_address;
    wire [127:0] read_data;


    packed_buffer128 DUT (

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


        // Write known 128-bit word

        write_enable = 1;
        write_address = 4'd3;

        write_data = 128'h100F0E0D_0C0B0A09_08070605_04030201;

        #10;

        write_enable = 0;


        // Read address 3

        read_address = 4'd3;

        #10;


        if (read_data ==
            128'h100F0E0D_0C0B0A09_08070605_04030201)

            $display("PACKED BUFFER PASS");

        else

            $display(
                "PACKED BUFFER FAIL: Got %h",
                read_data
            );


        $display("==============================");
        $display("PACKED BUFFER TEST COMPLETE");
        $display("==============================");


        #10;

        $finish;

    end

endmodule