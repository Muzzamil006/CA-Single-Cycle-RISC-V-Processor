`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Muddassir Ali
// Module Name: top_fsm_system
// Project Name: Counter
// Target Devices: Basys 3
//
// FSM: IDLE (wait for non-zero switches) -> COUNT (count down, switches ignored)
//      -> IDLE when the counter reaches zero.
// Reset (debounced button) has priority in every state: it returns to IDLE and
// clears the counter and the LEDs.
//////////////////////////////////////////////////////////////////////////////////

module top_fsm_system #(
    parameter HALF_PERIOD = 50_000_000      // 1 Hz tick on hardware; overridden in simulation
)(
    input  wire        clk,
    input  wire        pbin,
    input  wire [15:0] physical_sw,
    output wire [15:0] physical_leds
);

    // DEBOUNCER (cleans up the physical reset button signal)
    wire        rst_clean;
    wire [31:0] switch_data;                 // value read from the switches
    reg  [31:0] led_write_data = 32'd0;      // counter value goes here
    wire        slow_clk;

    debouncer rst_db (
        .clk(clk),
        .pbin(pbin),
        .pbout(rst_clean)                    // clean reset signal
    );

    leds switch_reader (
        .clk(clk), .rst(rst_clean),
        .btns(16'd0),                        // not used for this FSM
        .writeData(32'd0),                   // we don't write to switches
        .writeEnable(1'b0),                  // disabled
        .readEnable(1'b1),                   // always on so we can monitor switches
        .memAddress(30'd0),
        .switches(physical_sw),              // physical switches
        .readData(switch_data)               // switch value
    );

    switches led_writer (
        .clk(clk), .rst(rst_clean),
        .writeData(led_write_data),
        .writeEnable(1'b1),                  // always on so LEDs update every clock
        .readEnable(1'b0), .memAddress(30'd0),
        .readData(),                         // ignored
        .leds(physical_leds)
    );

    clock_divider #(.HALF_PERIOD(HALF_PERIOD)) ticker (
        .clk_in(clk),                        // 100 MHz fast clock
        .rst(rst_clean),                     // clean reset
        .clk_out(slow_clk)                   // 1 Hz slow clock
    );

    // ------------------------------------------------------------------
    // FSM AND COUNTER LOGIC
    // Runs on the fast clock; the slow clock is turned into a one-clock
    // enable pulse (tick) so reset is immediate.
    // ------------------------------------------------------------------
    localparam IDLE  = 1'b0;
    localparam COUNT = 1'b1;

    reg        state   = IDLE;
    reg [15:0] counter = 16'd0;

    reg slow_clk_d = 1'b0;
    always @(posedge clk) slow_clk_d <= slow_clk;
    wire tick = slow_clk & ~slow_clk_d;

    always @(posedge clk) begin
        if (rst_clean) begin                         // reset wins in every state
            state          <= IDLE;
            counter        <= 16'd0;
            led_write_data <= 32'd0;
        end else begin
            case (state)
                IDLE: begin
                    if (switch_data[15:0] != 16'd0) begin   // non-zero input
                        counter        <= switch_data[15:0];// latch once
                        led_write_data <= {16'd0, switch_data[15:0]};
                        state          <= COUNT;
                    end
                end

                COUNT: begin                                 // switches ignored
                    if (tick) begin
                        if (counter == 16'd0) begin
                            state <= IDLE;                   // reached zero
                        end else begin
                            counter        <= counter - 16'd1;
                            led_write_data <= {16'd0, counter - 16'd1};
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
