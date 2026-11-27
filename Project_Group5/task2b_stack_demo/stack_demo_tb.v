`timescale 1ns / 1ps
module stack_demo_tb;
    reg         clk = 1'b0;
    reg         rst = 1'b1;
    wire [15:0] leds;
    wire [31:0] pc, instruction;
    reg  [31:0] errors = 32'd0;
    reg         done = 1'b0;

    TopLevelProcessor #(.MEM_FILE("stack_demo_sim.mem")) dut(
        .clk(clk), .rst(rst), .switches(16'd0), .leds(leds),
        .pc_out(pc), .instruction_out(instruction), .write_back_out()
    );

    always #5 clk = ~clk;

    task expect_led(input [15:0] value);
        integer n;
        begin
            n = 0;
            while (leds !== value && n < 5000) begin @(posedge clk); n = n + 1; end
            if (leds !== value) begin errors = errors + 1; $display("FAIL expected led %0d got %0d", value, leds); end
        end
    endtask

    integer k;
    initial begin
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;
        for (k = 0; k < 2; k = k + 1) begin
            expect_led(16'd1); expect_led(16'd3); expect_led(16'd6);
            expect_led(16'd10); expect_led(16'd15);
            expect_led(16'd0);              // cleared before pop
            expect_led(16'd15);             // value restored from stack
            expect_led(16'd5);              // andi result
            expect_led(16'd13);             // ori result
        end
        if (dut.mem_sys.dmem.mem[63] !== 32'd15) begin errors = errors + 1; $display("FAIL stack word"); end
        if (dut.rf.regs[8] !== 32'd256) begin errors = errors + 1; $display("FAIL sp"); end
        done = 1'b1;
        $display("done=%0d errors=%0d", done, errors);
        #20 $finish;
    end

    initial begin #20000000; $display("TIMEOUT errors=%0d", errors + 1); $finish; end
endmodule
