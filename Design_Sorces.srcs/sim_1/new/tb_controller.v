`timescale 1ns / 1ps

module tb_controller;

    reg clk;
    reg reset;
    reg start;
    reg load_done;
    reg compute_done;

    wire load_en;
    wire compute_en;
    wire busy;
    wire done;

    integer pass_count;
    integer fail_count;

    controller DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .load_done(load_done),
        .compute_done(compute_done),
        .load_en(load_en),
        .compute_en(compute_en),
        .busy(busy),
        .done(done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_outputs;
        input expected_load;
        input expected_compute;
        input expected_busy;
        input expected_done;
        input [8*32-1:0] test_name;

        begin
            if ((load_en === expected_load) &&
                (compute_en === expected_compute) &&
                (busy === expected_busy) &&
                (done === expected_done)) begin

                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display(
                    "Actual: load=%b compute=%b busy=%b done=%b",
                    load_en, compute_en, busy, done
                );

                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        reset        = 1'b0;
        start        = 1'b0;
        load_done    = 1'b0;
        compute_done = 1'b0;
        pass_count   = 0;
        fail_count   = 0;

        $display("========================================");
        $display("CONTROLLER TEST STARTED");
        $display("========================================");

        // Test 1: Reset into IDLE.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;
        check_outputs(0, 0, 0, 0, "Reset / IDLE");

        @(negedge clk);
        reset = 1'b0;

        // Test 2: Start the load phase.
        start = 1'b1;

        @(posedge clk);
        #1;
        check_outputs(1, 0, 1, 0, "LOAD state");

        // Test 3: Loading complete; enter COMPUTE.
        @(negedge clk);
        start = 1'b0;
        load_done = 1'b1;

        @(posedge clk);
        #1;
        check_outputs(0, 1, 1, 0, "COMPUTE state");

        // Test 4: Computation complete; enter DONE.
        @(negedge clk);
        load_done = 1'b0;
        compute_done = 1'b1;

        @(posedge clk);
        #1;
        check_outputs(0, 0, 0, 1, "DONE state");

        // Test 5: Return to IDLE.
        @(negedge clk);
        compute_done = 1'b0;

        @(posedge clk);
        #1;
        check_outputs(0, 0, 0, 0, "Return to IDLE");

        $display("========================================");
        $display("CONTROLLER TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 5) && (fail_count == 0))
            $display("CONTROLLER VERIFICATION: PASS");
        else
            $display("CONTROLLER VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule