`timescale 1ns / 1ps
module DemoProcessor_tb;
    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [15:0] switches = 16'd0;
    wire [15:0] leds;
    wire [31:0] pc, instruction, write_back;
    reg  [31:0] errors = 32'd0;
    reg         done = 1'b0;

    TopLevelProcessor #(.MEM_FILE("demo_program.mem")) dut(
        .clk(clk), .rst(rst), .switches(switches), .leds(leds),
        .pc_out(pc), .instruction_out(instruction), .write_back_out(write_back)
    );

    always #5 clk = ~clk;

    task check_reg(input integer idx, input [31:0] expected);
        begin
            if (dut.rf.regs[idx] !== expected) begin
                errors = errors + 1;
                $display("FAIL x%0d = %h, expected %h", idx, dut.rf.regs[idx], expected);
            end
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;
        repeat (70) @(posedge clk);
        #1;
        if (pc !== 32'd80) begin errors = errors + 1; $display("FAIL pc = %0d", pc); end
        check_reg(1,  32'd5);
        check_reg(2,  32'hFFFFFFFD);
        check_reg(3,  32'd4);
        check_reg(4,  32'd253);
        check_reg(5,  32'd0);
        check_reg(6,  32'd1);
        check_reg(7,  32'd2);
        check_reg(8,  32'd64);
        check_reg(9,  32'd4);
        check_reg(10, 32'd0);
        check_reg(11, 32'd7);
        check_reg(12, 32'd13);
        if (dut.mem_sys.dmem.mem[15] !== 32'd4) begin errors = errors + 1; $display("FAIL mem[15]"); end
        done = 1'b1;
        $display("done=%0d errors=%0d", done, errors);
        #20 $finish;
    end
endmodule
