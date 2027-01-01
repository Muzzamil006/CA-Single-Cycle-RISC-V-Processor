`timescale 1ns / 1ps
module debouncer #(
    parameter COUNT_MAX = 1_000_000
)(
    input clk,
    input pbin,
    output reg pbout = 1'b0
);
    reg        sync0 = 1'b0;
    reg        sync1 = 1'b0;
    reg [31:0] count = 32'd0;

    always @(posedge clk) begin
        sync0 <= pbin;
        sync1 <= sync0;
        if (sync1 == pbout)
            count <= 32'd0;
        else if (count == COUNT_MAX - 1) begin
            pbout <= sync1;
            count <= 32'd0;
        end else
            count <= count + 32'd1;
    end
endmodule