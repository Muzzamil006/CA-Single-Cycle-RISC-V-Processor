`timescale 1ns / 1ps
module top_fpga_stack_demo #(
    parameter HALF_PERIOD = 5,
    parameter MEM_FILE = "stack_demo.mem"
)(
    input  wire        clk,
    input  wire        pbin,
    output wire [15:0] physical_leds
);
    wire rst_clean;
    wire clk_slow_raw;
    wire clk_cpu;

    debouncer rst_db(.clk(clk), .pbin(pbin), .pbout(rst_clean));

    clock_divider #(.HALF_PERIOD(HALF_PERIOD)) clk_div(
        .clk_in(clk),
        .rst(1'b0),
        .clk_out(clk_slow_raw)
    );

    BUFG cpu_clk_buf(.I(clk_slow_raw), .O(clk_cpu));

    reg rst_meta = 1'b1;
    reg rst_sync = 1'b1;
    always @(posedge clk_cpu) begin
        rst_meta <= rst_clean;
        rst_sync <= rst_meta;
    end

    TopLevelProcessor #(.MEM_FILE(MEM_FILE)) cpu(
        .clk(clk_cpu),
        .rst(rst_sync),
        .switches(16'b0),
        .leds(physical_leds),
        .pc_out(),
        .instruction_out()
    );
endmodule
