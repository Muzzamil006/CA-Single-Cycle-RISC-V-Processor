`timescale 1ns/1ps

module MemorySystem_tb;
    reg clk = 0;
    reg rst = 1;
    reg [31:0] address = 0;
    reg readEnable = 0, writeEnable = 0;
    reg [31:0] writeData = 0;
    reg [15:0] switches = 0;
    wire [31:0] readData;
    wire [15:0] leds;

    integer errors = 0;

    addressDecoderTop dut(
        .clk(clk), .rst(rst),
        .address(address),
        .readEnable(readEnable), .writeEnable(writeEnable),
        .writeData(writeData),
        .switches(switches),
        .readData(readData),
        .leds(leds)
    );

    always #5 clk = ~clk;

    task write(input [31:0] a, input [31:0] d);
        begin
            @(negedge clk);
            address = a; writeData = d; writeEnable = 1; readEnable = 0;
            @(negedge clk);
            writeEnable = 0;
        end
    endtask

    task read_check(input [31:0] a, input [31:0] expected);
        begin
            @(negedge clk);
            address = a; readEnable = 1; writeEnable = 0;
            #1;
            if (readData !== expected) errors = errors + 1;
            @(negedge clk);
            readEnable = 0;
        end
    endtask

    initial begin
        $dumpfile("MemorySystem_tb.vcd");
        $dumpvars(0, MemorySystem_tb);

        repeat (3) @(negedge clk);
        rst = 0;

        write(32'd0,   32'hDEADBEEF);
        write(32'd100, 32'h12345678);
        write(32'd511, 32'hCAFEF00D);
        read_check(32'd0,   32'hDEADBEEF);
        read_check(32'd100, 32'h12345678);
        read_check(32'd511, 32'hCAFEF00D);

        write(32'd512, 32'h0000A5A5);
        @(negedge clk);
        if (leds !== 16'hA5A5) errors = errors + 1;
        write(32'd528, 32'h0000FFFF);
        @(negedge clk);
        if (leds !== 16'hFFFF) errors = errors + 1;
        read_check(32'd0, 32'hDEADBEEF);

        switches = 16'h1234;
        repeat (2) @(negedge clk);
        read_check(32'd848, 32'h00001234);
        switches = 16'hBEEF;
        repeat (2) @(negedge clk);
        read_check(32'd768, 32'h0000BEEF);

        write(32'd848, 32'hFFFFFFFF);
        read_check(32'd0, 32'hDEADBEEF);
        if (leds !== 16'hFFFF) errors = errors + 1;

        repeat (3) @(negedge clk);
        $finish;
    end
endmodule
