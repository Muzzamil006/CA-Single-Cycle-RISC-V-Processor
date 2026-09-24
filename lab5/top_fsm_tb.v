`timescale 1ns / 1ps
// Testbench for top_fsm_system (HALF_PERIOD = 2 -> one decrement every ~6 clocks)
module top_fsm_tb;

    reg         clk  = 0;
    reg         pbin = 1;              // start in reset
    reg  [15:0] physical_sw = 16'd0;
    wire [15:0] physical_leds;
    integer     errors = 0;
    integer     t;
    integer     flicker;

    top_fsm_system #(.HALF_PERIOD(2)) dut (
        .clk(clk), .pbin(pbin),
        .physical_sw(physical_sw), .physical_leds(physical_leds)
    );

    always #5 clk = ~clk;              // 100 MHz

    task expect_leds(input [15:0] v, input [255:0] msg);
        begin
            if (physical_leds !== v) begin
                errors = errors + 1;
                $display("FAIL @%0t: %0s  leds=%0d expected %0d", $time, msg, physical_leds, v);
            end else
                $display("PASS @%0t: %0s  leds=%0d", $time, msg, physical_leds);
        end
    endtask

    task wait_leds(input [15:0] v, input [255:0] msg);
        begin
            t = 0;
            while (physical_leds !== v && t < 300) begin @(posedge clk); t = t + 1; end
            #1 expect_leds(v, msg);
        end
    endtask

    // wait until LEDs have been 0 for a few clocks while switches are 0 (FSM back in waiting)
    task wait_idle;
        begin
            t = 0;
            while (physical_leds !== 16'd0 && t < 300) begin @(posedge clk); t = t + 1; end
            repeat (20) @(posedge clk);
            #1 expect_leds(16'd0, "back in input-waiting, LEDs cleared");
        end
    endtask

    initial begin
        $dumpfile("top_fsm.vcd");
        $dumpvars(0, top_fsm_tb);

        // reset, then switches = 0 -> stays waiting
        repeat (3) @(posedge clk);
        @(negedge clk) pbin = 0;
        repeat (10) @(posedge clk);
        #1 expect_leds(16'd0, "sw = 0 stays waiting");

        // sw = 5: latch, show, count 5..0, later switch changes ignored
        @(negedge clk) physical_sw = 16'd5;
        wait_leds(16'd5, "latched 5 on LEDs");
        @(negedge clk) physical_sw = 16'd9;            // must be ignored
        wait_leds(16'd4, "counts to 4 (sw=9 ignored)");
        wait_leds(16'd3, "counts to 3");
        wait_leds(16'd2, "counts to 2");
        wait_leds(16'd1, "counts to 1");
        @(negedge clk) physical_sw = 16'd0;
        wait_leds(16'd0, "counts to 0");
        wait_idle;

        // reset in the middle of a countdown (switches left ON, reset held for 15 clocks)
        @(negedge clk) physical_sw = 16'd8;
        wait_leds(16'd6, "counting 8 -> 6");
        @(negedge clk) pbin = 1;
        flicker = 0;
        repeat (15) begin @(posedge clk); #1 if (physical_leds !== 16'd0) flicker = flicker + 1; end
        if (flicker > 2) begin errors = errors + 1; $display("FAIL: LEDs lit %0d times while reset held", flicker); end
        else $display("PASS: LEDs stayed cleared while reset held");
        @(negedge clk) physical_sw = 16'd0;
        @(negedge clk) pbin = 0;
        repeat (10) @(posedge clk);
        #1 expect_leds(16'd0, "stays waiting after reset");

        // sw = 1
        @(negedge clk) physical_sw = 16'd1;
        wait_leds(16'd1, "latched 1");
        @(negedge clk) physical_sw = 16'd0;
        wait_idle;

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
