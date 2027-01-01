`timescale 1ns / 1ps
module MemorySystem(
    input         clk,
    input         rst,
    input  [31:0] address,
    input         readEnable,
    input         writeEnable,
    input  [31:0] writeData,
    input  [15:0] switches,
    output [31:0] readData,
    output [15:0] leds
);
    wire DataMemWrite, DataMemRead, LEDWrite, SwitchReadEnable;
    wire [31:0] memData;
    wire [31:0] switchData;
    wire [31:0] ledReadUnused;

    AddressDecoder dec(
        .address(address[9:0]),
        .readEnable(readEnable),
        .writeEnable(writeEnable),
        .DataMemWrite(DataMemWrite),
        .DataMemRead(DataMemRead),
        .LEDWrite(LEDWrite),
        .SwitchReadEnable(SwitchReadEnable)
    );

    DataMemory dmem(
        .clk(clk),
        .MemWrite(DataMemWrite),
        .address({2'b00, address[8:2]}),
        .write_data(writeData),
        .read_data(memData)
    );

    switches led_block(
        .clk(clk),
        .rst(rst),
        .writeData(writeData),
        .writeEnable(LEDWrite),
        .readEnable(1'b0),
        .memAddress(address[31:2]),
        .readData(ledReadUnused),
        .leds(leds)
    );

    leds switch_block(
        .clk(clk),
        .rst(rst),
        .btns(16'b0),
        .writeData(writeData),
        .writeEnable(1'b0),
        .readEnable(SwitchReadEnable),
        .memAddress(address[31:2]),
        .switches(switches),
        .readData(switchData)
    );

    assign readData = DataMemRead      ? memData :
                      SwitchReadEnable ? switchData :
                                         32'b0;
endmodule
