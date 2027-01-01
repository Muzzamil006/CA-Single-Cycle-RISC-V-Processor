`timescale 1ns / 1ps
module srl_32(input [31:0] a, input [4:0] shamt, output [31:0] y);
    assign y = a >> shamt;
endmodule