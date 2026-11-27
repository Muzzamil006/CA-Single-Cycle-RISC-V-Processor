`timescale 1ns / 1ps
module ALU_top_tb;
    reg         clk = 0;
    reg         pbin = 0;
    reg         pbnext = 0;
    reg  [15:0] physical_sw = 16'd0;
    wire [15:0] physical_leds;

    reg  [31:0] expected;
    integer     errors = 0;
    integer     k;
    reg         done = 0;

    localparam [31:0] A = 32'h10101010;
    localparam [31:0] B = 32'h01010101;

    ALU_top #(.DEBOUNCE_MAX(4)) dut (
        .clk(clk), .pbin(pbin), .pbnext(pbnext),
        .physical_sw(physical_sw), .physical_leds(physical_leds)
    );

    always #5 clk = ~clk;

    function [31:0] model(input [3:0] c);
        case (c)
            4'b0000: model = A & B;
            4'b0001: model = A | B;
            4'b0010: model = A + B;
            4'b0011: model = A ^ B;
            4'b0110: model = A - B;
            4'b0100: model = A << B[4:0];
            4'b0101: model = A >> B[4:0];
            default: model = 32'b0;
        endcase
    endfunction

    task press_next;
        begin
            pbnext = 1;
            repeat (20) @(posedge clk);
            pbnext = 0;
            repeat (20) @(posedge clk);
        end
    endtask

    task check_leds(input [15:0] value);
        begin
            if (physical_leds !== value)
                errors = errors + 1;
        end
    endtask

    task test_op(input [3:0] c);
        begin
            physical_sw = {12'd0, c};
            expected = model(c);
            repeat (10) @(posedge clk);
            check_leds(expected[15:0]);
            press_next;
            check_leds(expected[31:16]);
            press_next;
            check_leds({15'd0, expected == 32'b0});
            press_next;
            check_leds(expected[15:0]);
        end
    endtask

    initial begin
        repeat (10) @(posedge clk);
        for (k = 0; k < 16; k = k + 1)
            test_op(k[3:0]);

        physical_sw = 16'd2;
        repeat (10) @(posedge clk);
        press_next;
        pbin = 1;
        repeat (20) @(posedge clk);
        check_leds(16'd0);
        pbin = 0;
        repeat (20) @(posedge clk);
        check_leds(model(4'd2) & 32'hFFFF);

        done = 1;
        #20;
        $finish;
    end
endmodule