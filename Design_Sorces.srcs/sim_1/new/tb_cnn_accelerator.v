`timescale 1ns / 1ps

module tb_cnn_accelerator;
    reg clk;
    reg reset;
    reg start;
    reg load_done;
    reg compute_done;
    reg clear_acc;
    reg [127:0] activation;
    reg [127:0] weight;
    wire [31:0] result;
    wire load_en;
    wire compute_en;
    wire busy;
    wire done;
    integer pass_count;
    integer fail_count;

    cnn_accelerator DUT (
        .clk          (clk),
        .reset        (reset),
        .start        (start),
        .load_done    (load_done),
        .compute_done (compute_done),
        .clear_acc    (clear_acc),
        .activation   (activation),
        .weight       (weight),
        .result       (result),
        .load_en      (load_en),
        .compute_en   (compute_en),
        .busy         (busy),
        .done         (done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_result;
        input signed [31:0] expected;
        input [8*32-1:0] test_name;

        begin
            if ($signed(result) === expected) begin
                $display(
                    "PASS: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, $signed(result)
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, $signed(result)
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
        clear_acc    = 1'b0;
        activation   = 128'd0;
        weight       = 128'd0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("CNN ACCELERATOR INTEGRATION TEST");
        $display("========================================");

        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        check_result(32'sd0, "Reset");

        @(negedge clk);
        reset = 1'b0;

        clear_acc = 1'b1;

        @(posedge clk);
        #1;

        check_result(32'sd0, "Clear accumulator");

        @(negedge clk);
        clear_acc = 1'b0;

        start = 1'b1;

        @(posedge clk);
        #1;

        if ((load_en === 1'b1) && (busy === 1'b1)) begin
            $display("PASS: Controller enters LOAD");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Controller enters LOAD");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        start = 1'b0;

        activation[7:0] = 8'sd3;
        weight[7:0]     = 8'sd4;

        load_done = 1'b1;

        @(posedge clk);
        #1;

        if ((compute_en === 1'b1) && (busy === 1'b1)) begin
            $display("PASS: Controller enters COMPUTE");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Controller enters COMPUTE");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        load_done = 1'b0;
        compute_done = 1'b1;

        @(posedge clk);
        #1;

        check_result(32'sd12, "Lane 0 MAC: 3 * 4");

        if (done === 1'b1) begin
            $display("PASS: Controller asserts DONE");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Controller asserts DONE");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        compute_done = 1'b0;

        @(posedge clk);
        #1;

        if ((done === 1'b0) && (busy === 1'b0)) begin
            $display("PASS: Controller returns to IDLE");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Controller returns to IDLE");
            fail_count = fail_count + 1;
        end

        $display("========================================");
        $display("INTEGRATION TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 7) && (fail_count == 0))
            $display("INTEGRATION VERIFICATION: PASS");
        else
            $display("INTEGRATION VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule