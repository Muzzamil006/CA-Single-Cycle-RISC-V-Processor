`timescale 1ns / 1ps
module TopLevelProcessor_tb;
    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [15:0] switches = 16'd0;
    wire [15:0] leds;
    wire [31:0] pc, instruction;
    reg  [31:0] errors = 32'd0;
    reg         done = 1'b0;

    TopLevelProcessor #(.MEM_FILE("fsm_program_sim.mem")) dut(
        .clk(clk),
        .rst(rst),
        .switches(switches),
        .leds(leds),
        .pc_out(pc),
        .instruction_out(instruction)
    );

    always #5 clk = ~clk;

    task expect_led(input [15:0] value, input integer max_cycles);
        integer n;
        begin
            n = 0;
            while (leds !== value && n < max_cycles) begin
                @(posedge clk);
                n = n + 1;
            end
            if (leds !== value) errors = errors + 1;
        end
    endtask

    task run_countdown(input [15:0] start);
        integer k;
        begin
            switches = start;
            expect_led(start, 2000);
            for (k = start - 1; k >= 0; k = k - 1)
                expect_led(k[15:0], 2000);
            switches = 16'd0;
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;

        repeat (200) @(posedge clk);
        if (leds !== 16'd0) errors = errors + 1;
        if (pc < 32'd16 || pc > 32'd20) errors = errors + 1;

        run_countdown(16'd3);
        repeat (200) @(posedge clk);
        if (leds !== 16'd0) errors = errors + 1;

        run_countdown(16'd5);
        repeat (200) @(posedge clk);
        if (leds !== 16'd0) errors = errors + 1;

        done = 1'b1;
        #20 $finish;
    end

    initial begin
        #5000000;
        errors = errors + 32'h8000_0000;
        $finish;
    end
endmodule
