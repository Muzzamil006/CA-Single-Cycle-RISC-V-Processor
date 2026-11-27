`timescale 1ns / 1ps
module mux_result_32(
    input [31:0] slice_result,
    input [31:0] sll_result,
    input [31:0] srl_result,
    input [3:0]  sel,
    output reg [31:0] y
);
    always @(*) begin
        case (sel)
            4'b0000,
            4'b0001,
            4'b0010,
            4'b0011,
            4'b0110: y = slice_result;
            4'b0100: y = sll_result;
            4'b0101: y = srl_result;
            default: y = 32'b0;
        endcase
    end
endmodule