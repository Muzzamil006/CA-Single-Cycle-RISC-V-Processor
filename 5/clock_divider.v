`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Muddassir Ali
// Module Name: clock_divider
// Project Name: Counter
// Target Devices: Basys 3
//
// clk_out toggles every (HALF_PERIOD) input clocks.
// Default: 100 MHz / (2 * 50,000,000) = 1 Hz.
// The testbench overrides HALF_PERIOD, so no source edits are needed between
// simulation and hardware.
//////////////////////////////////////////////////////////////////////////////////

module clock_divider #(
    parameter HALF_PERIOD = 50_000_000
)(
    input  wire clk_in,          // 100 MHz board clock
    input  wire rst,             // clean reset
    output reg  clk_out = 1'b0   // slow clock
);

    reg [31:0] count = 32'd0;

    always @(posedge clk_in) begin
        if (rst) begin
            count   <= 32'd0;
            clk_out <= 1'b0;
        end
        else if (count == HALF_PERIOD - 1) begin
            count   <= 32'd0;
            clk_out <= ~clk_out;
        end
        else begin
            count <= count + 32'd1;
        end
    end

endmodule
