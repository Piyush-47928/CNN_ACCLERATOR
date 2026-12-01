`timescale 1ns / 1ps

module tb_parllel_mac();

    reg [127:0] activation;
    reg [127:0] weight;
    reg [511:0] acc;

    wire [511:0] out;

    parllel_mac DUT(
        .activation(activation),
        .weight(weight),
        .acc(acc),
        .out(out)
    );

    integer j;

    initial begin

        activation = 0;
        weight     = 0;
        acc        = 0;

        for (j = 0; j < 16; j = j + 1) begin

            activation[j*8 +: 8] = j;
            weight[j*8 +: 8]     = j;
            acc[j*32 +: 32]      = j;
           
        end
        #10;
        
        for (j = 0; j < 16; j = j + 1) begin
            $display("Lane %0d Output = %0d", j, $signed(out[j*32 +: 32]));
        end 
        activation[7:0] = -2;
        weight[7:0]     = -4;
        acc[31:0]       = 22;

        #10;

        $display("Lane 0 Output = %0d", $signed(out[31:0]));

        $finish;

    end

endmodule