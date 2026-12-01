`timescale 1ns / 1ps

module tb_int8_mac_python_compare;

    reg signed [7:0] A;
    reg signed [7:0] B;
    reg signed [31:0] ACC;

    wire signed [31:0] OUT;

    integer pass_count;
    integer fail_count;

    int8_mac DUT (
        .A(A),
        .B(B),
        .ACC(ACC),
        .OUT(OUT)
    );

    task check_result;

        input signed [7:0] test_A;
        input signed [7:0] test_B;
        input signed [31:0] test_ACC;
        input signed [31:0] expected;

        begin

            A = test_A;
            B = test_B;
            ACC = test_ACC;

            #10;

            if (OUT === expected) begin

                $display(
                    "PASS: A=%0d B=%0d ACC=%0d OUT=%0d",
                    A, B, ACC, OUT
                );

                pass_count = pass_count + 1;

            end
            else begin

                $display(
                    "FAIL: A=%0d B=%0d ACC=%0d EXPECTED=%0d ACTUAL=%0d",
                    A, B, ACC, expected, OUT
                );

                fail_count = fail_count + 1;

            end

        end

    endtask


    initial begin

        $display("======================================");
        $display("STARTING PYTHON <-> VERILOG TEST");
        $display("======================================");

        pass_count = 0;
        fail_count = 0;

        A = 0;
        B = 0;
        ACC = 0;

        #10;

        check_result(8'sd5,    -8'sd3,   32'sd0,   -32'sd15);
        check_result(-8'sd5,    8'sd3,   32'sd0,   -32'sd15);
        check_result(-8'sd5,   -8'sd3,   32'sd0,    32'sd15);
        check_result(8'sd127,   8'sd127, 32'sd0, 32'sd16129);
        check_result(-8'sd127,  8'sd127, 32'sd0, -32'sd16129);
        check_result(8'sd0,     8'sd127, 32'sd100,   32'sd100);
        check_result(8'sd12,   -8'sd8,   32'sd50,   -32'sd46);

        $display("--------------------------------------");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);
        $display("--------------------------------------");

        if (fail_count == 0)
            $display("PYTHON <-> VERILOG MATCH: PASS");
        else
            $display("PYTHON <-> VERILOG MATCH: FAIL");

        $finish;

    end

endmodule