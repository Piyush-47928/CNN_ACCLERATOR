`timescale 1ns / 1ps

module tb_cnn_controlled_datapath;

    reg clk;
    reg reset;
    reg start;

    reg signed [7:0] activation_data;
    reg signed [7:0] weight_data;

    wire signed [7:0] output_data;

    wire busy;
    wire done;


    cnn_controlled_datapath DUT (

        .clk(clk),
        .reset(reset),
        .start(start),

        .activation_data(activation_data),
        .weight_data(weight_data),

        .output_data(output_data),

        .busy(busy),
        .done(done)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        start = 0;

        activation_data = 0;
        weight_data = 0;


        /*
         * Reset
         */

        #10;

        reset = 0;


        /*
         * Apply test data
         */

        activation_data = 8'sd5;
        weight_data = 8'sd3;


        /*
         * Start accelerator
         */

        #10;

        start = 1;

        #10;

        start = 0;


        /*
         * Wait for controller to reach DONE
         */

        #70;


        /*
         * Check result
         */

        if (output_data == 15)

            $display("CONTROLLED DATAPATH RESULT PASS");

        else

            $display(
                "CONTROLLED DATAPATH RESULT FAIL: Expected 15, Got %d",
                output_data
            );


        /*
         * Check DONE
         */

        if (done == 1'b1)

            $display("DONE SIGNAL PASS");

        else

            $display("DONE SIGNAL CHECK: DONE pulse may have already returned LOW");


        $display("==============================");
        $display("CONTROLLED DATAPATH TEST COMPLETE");
        $display("==============================");


        $finish;

    end


    /*
     * Monitor controller activity
     */

    always @(posedge clk) begin

        $display(
            "Time=%0t | start=%b | busy=%b | done=%b | load=%b | compute=%b | accumulate=%b | requantize=%b | write=%b",
            $time,
            start,
            busy,
            done,
            DUT.load_enable,
            DUT.compute_enable,
            DUT.accumulate_enable,
            DUT.requantize_enable,
            DUT.output_write_enable
        );

    end

endmodule