`timescale 1ns / 1ps

module tb_multi_word_memory_core;

    reg clk;
    reg reset;
    reg start;

    wire [127:0] output_int8;
    wire busy;
    wire done;

    multi_word_memory_core DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .output_int8(output_int8),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin

        clk   = 1'b0;
        reset = 1'b1;
        start = 1'b0;

        /*
         * ------------------------------------------------
         * WORD 0
         * activation = 1
         * weight     = 2
         * ------------------------------------------------
         */
        for (i = 0; i < 16; i = i + 1) begin
            DUT.activation_memory[0][i*8 +: 8] = 8'sd1;
            DUT.weight_memory[0][i*8 +: 8]     = 8'sd2;
        end

        /*
         * ------------------------------------------------
         * WORD 1
         * activation = 2
         * weight     = 2
         * ------------------------------------------------
         */
        for (i = 0; i < 16; i = i + 1) begin
            DUT.activation_memory[1][i*8 +: 8] = 8'sd2;
            DUT.weight_memory[1][i*8 +: 8]     = 8'sd2;
        end

        /*
         * ------------------------------------------------
         * WORD 2
         * activation = 3
         * weight     = 2
         * ------------------------------------------------
         */
        for (i = 0; i < 16; i = i + 1) begin
            DUT.activation_memory[2][i*8 +: 8] = 8'sd3;
            DUT.weight_memory[2][i*8 +: 8]     = 8'sd2;
        end

        /*
         * ------------------------------------------------
         * WORD 3
         * activation = 4
         * weight     = 2
         * ------------------------------------------------
         */
        for (i = 0; i < 16; i = i + 1) begin
            DUT.activation_memory[3][i*8 +: 8] = 8'sd4;
            DUT.weight_memory[3][i*8 +: 8]     = 8'sd2;
        end

        /*
         * Release reset.
         */
        #10;
        reset = 1'b0;

        /*
         * Start accelerator.
         */
        #10;
        start = 1'b1;

        #10;
        start = 1'b0;

        /*
         * Wait until accelerator finishes.
         */
        wait(done);

        #1;

        $display("==============================");
        $display("MULTI-WORD MEMORY CORE TEST");
        $display("==============================");

        /*
         * Check all 16 lanes.
         */
        for (i = 0; i < 16; i = i + 1) begin

            if ($signed(output_int8[i*8 +: 8]) == 8'sd20)
                $display("Lane %0d PASS: Output = %0d",
                         i,
                         $signed(output_int8[i*8 +: 8]));
            else
                $display("Lane %0d FAIL: Output = %0d",
                         i,
                         $signed(output_int8[i*8 +: 8]));

        end

        /*
         * Final automatic check.
         */
        if (output_int8 == {
            16{8'h14}
        })
            $display("MULTI-WORD ACCUMULATION PASS");
        else
            $display("MULTI-WORD ACCUMULATION FAIL: Output = %h",
                     output_int8);

        $display("==============================");

        #10;
        $finish;

    end

endmodule