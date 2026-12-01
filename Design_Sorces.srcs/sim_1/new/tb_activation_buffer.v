`timescale 1ns / 1ps

module tb_activation_buffer;

    reg clk;
    reg reset;

    reg write_en;
    reg [3:0] write_addr;
    reg [7:0] write_data;

    reg read_en;
    reg [3:0] read_addr;

    wire [7:0] read_data;
    wire read_valid;

    integer pass_count;
    integer fail_count;

    activation_buffer DUT (
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data),
        .read_valid(read_valid)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task write_byte;
        input [3:0] addr;
        input [7:0] value;
        begin
            @(negedge clk);
            write_en = 1'b1;
            write_addr = addr;
            write_data = value;

            @(posedge clk);
            #1;

            @(negedge clk);
            write_en = 1'b0;
        end
    endtask

    task read_and_check;
        input [3:0] addr;
        input [7:0] expected;
        input [8*32-1:0] test_name;
        begin
            @(negedge clk);
            read_en = 1'b1;
            read_addr = addr;

            @(posedge clk);
            #1;

            if ((read_valid === 1'b1) &&
                (read_data === expected)) begin
                $display(
                    "PASS: %0s | Expected=%h Actual=%h",
                    test_name, expected, read_data
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%h Actual=%h Valid=%b",
                    test_name, expected, read_data, read_valid
                );
                fail_count = fail_count + 1;
            end

            @(negedge clk);
            read_en = 1'b0;
        end
    endtask

    initial begin
        reset = 1'b0;
        write_en = 1'b0;
        write_addr = 0;
        write_data = 0;
        read_en = 1'b0;
        read_addr = 0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("ACTIVATION BUFFER TEST STARTED");
        $display("========================================");

        // Test 1: Reset read interface.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if ((read_data === 8'h00) &&
            (read_valid === 1'b0)) begin
            $display("PASS: Reset read interface");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset read interface");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Write distinct values to separate addresses.
        write_byte(4'd3, 8'h25);
        write_byte(4'd7, 8'hA6);
        write_byte(4'd0, 8'h80);
        write_byte(4'd15, 8'h7F);

        // Tests 2-5: Read back the stored bytes.
        read_and_check(4'd3,  8'h25, "Address 3");
        read_and_check(4'd7,  8'hA6, "Address 7");
        read_and_check(4'd0,  8'h80, "Address 0 signed pattern");
        read_and_check(4'd15, 8'h7F, "Address 15");

        // Test 6: Read enable low; valid must deassert.
        @(posedge clk);
        #1;

        if (read_valid === 1'b0) begin
            $display("PASS: Read valid deasserts");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Read valid deasserts");
            fail_count = fail_count + 1;
        end

        $display("========================================");
        $display("ACTIVATION BUFFER TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 6) && (fail_count == 0))
            $display("ACTIVATION BUFFER VERIFICATION: PASS");
        else
            $display("ACTIVATION BUFFER VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule