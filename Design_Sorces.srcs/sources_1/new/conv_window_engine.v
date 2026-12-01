`timescale 1ns / 1ps

module conv_window_engine #(
    parameter MAP_WIDTH  = 5,
    parameter MAP_HEIGHT = 5
)(
    input wire clk,
    input wire reset,
    input wire start,

    input wire [MAP_WIDTH*MAP_HEIGHT*8-1:0] feature_map,
    input wire [71:0] kernel,

    output reg signed [31:0] result,
    output reg result_valid,
    output reg done,
    output wire busy
);

    localparam TOTAL_WINDOWS =
        (MAP_WIDTH - 2) * (MAP_HEIGHT - 2);

    localparam COUNT_WIDTH =
        (TOTAL_WINDOWS < 2) ? 1 : $clog2(TOTAL_WINDOWS + 1);

    wire [71:0] window_data;
    wire window_valid;
    wire window_done;
    wire generator_busy;

    reg [71:0] activation_window_reg;
    reg conv_start;
    reg engine_active;

    wire signed [31:0] conv_result;
    wire conv_done;

    reg [COUNT_WIDTH-1:0] result_count;

    assign busy = engine_active;

    feature_map_window_gen #(
        .MAP_WIDTH(MAP_WIDTH),
        .MAP_HEIGHT(MAP_HEIGHT)
    ) u_window_gen (
        .clk(clk),
        .reset(reset),
        .start(start && !engine_active),
        .feature_map(feature_map),
        .window_out(window_data),
        .valid(window_valid),
        .done(window_done),
        .busy(generator_busy)
    );

    conv3x3 u_conv3x3 (
        .clk(clk),
        .reset(reset),
        .start(conv_start),
        .activation_window(activation_window_reg),
        .weight_kernel(kernel),
        .result(conv_result),
        .done(conv_done)
    );

    always @(posedge clk) begin
        if (reset) begin
            activation_window_reg <= 72'b0;
            conv_start             <= 1'b0;
            engine_active          <= 1'b0;
            result                 <= 32'sd0;
            result_valid           <= 1'b0;
            done                   <= 1'b0;
            result_count           <= 0;
        end else begin
            conv_start   <= 1'b0;
            result_valid <= 1'b0;
            done         <= 1'b0;

            if (start && !engine_active) begin
                engine_active <= 1'b1;
                result_count  <= 0;
            end

            // Capture each window before the convolution consumes it.
            if (window_valid) begin
                activation_window_reg <= window_data;
                conv_start             <= 1'b1;
            end

            // The convolution result and done are registered.
            // Capture them on the following clock edge.
            if (conv_done) begin
                result       <= conv_result;
                result_valid <= 1'b1;

                if (result_count == TOTAL_WINDOWS - 1) begin
                    done          <= 1'b1;
                    engine_active <= 1'b0;
                end

                result_count <= result_count + 1'b1;
            end
        end
    end

endmodule