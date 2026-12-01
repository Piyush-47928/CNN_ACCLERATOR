`timescale 1ns / 1ps

module accelator_datapath(
    input wire [127:0] activation,
    input wire [127:0] weight,
    input wire [511:0] acc,
    output wire [511:0] result
    );
    
    parllel_mac MAC_ARRAY(
        .activation(activation),
        .weight(weight),
        .acc(acc),
        .out(result)
        );
            
endmodule
