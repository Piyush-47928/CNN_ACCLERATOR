`timescale 1ns / 1ps

module tb_multi_word_controller;

    reg clk;
    reg reset;
    reg start;

    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire address_enable;
    wire requantize_enable;
    wire output_write_enable;

    wire busy;
    wire done;

    wire [1:0] word_address;

    multi_word_controller DUT (
        .clk(clk),
        .reset(reset),
        .start(start),

        .load_enable(load_enable),
        .compute_enable(compute_enable),
        .accumulate_enable(accumulate_enable),
        .address_enable(address_enable),

        .requantize_enable(requantize_enable),
        .output_write_enable(output_write_enable),

        .busy(busy),
        .done(done),

        .word_address(word_address)
    );

    always #5 clk = ~clk;

    initial begin

        clk   = 1'b0;
        reset = 1'b1;
        start = 1'b0;

        #10;

        reset = 1'b0;

        #5;

        start = 1'b1;

        #10;

        start = 1'b0;

        /*
         * Wait for complete operation.
         */
        wait(done);

        /*
         * DONE should occur after processing
         * addresses 0, 1, 2 and 3.
         */

        $display("==============================");
        $display("MULTI-WORD CONTROLLER RESULTS");
        $display("==============================");

        $display("Final address = %d", word_address);

        if (word_address == 2'd3)
            $display("ADDRESS SEQUENCE PASS");
        else
            $display("ADDRESS SEQUENCE FAIL");

        if (done == 1'b1)
            $display("DONE SIGNAL PASS");
        else
            $display("DONE SIGNAL FAIL");

        $display("==============================");

        $finish;

    end

endmodule