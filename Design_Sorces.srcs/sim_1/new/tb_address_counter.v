`timescale 1ns / 1ps

module tb_address_counter;

    reg clk;
    reg reset;
    reg enable;
    reg clear;

    wire [3:0] address;


    address_counter DUT (

        .clk(clk),
        .reset(reset),
        .enable(enable),
        .clear(clear),
        .address(address)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        enable = 0;
        clear = 0;

        #10;

        reset = 0;

        enable = 1;

        #80;

        enable = 0;

        if (address == 4'd8)

            $display("ADDRESS COUNTER PASS");

        else

            $display(
                "ADDRESS COUNTER FAIL: Got %d",
                address
            );


        clear = 1;

        #10;

        clear = 0;

        if (address == 4'd0)

            $display("COUNTER CLEAR PASS");

        else

            $display(
                "COUNTER CLEAR FAIL: Got %d",
                address
            );


        $display("==============================");
        $display("ADDRESS COUNTER TEST COMPLETE");
        $display("==============================");


        #10;

        $finish;

    end

endmodule