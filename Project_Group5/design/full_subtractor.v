`timescale 1ns / 1ps
module full_subtractor(input a, input b, input bin, output diff, output bout);
    wire axb, axb_n, a_n, a_n_b, axb_n_bin;
    xor_op x1(a, b, axb);
    xor_op x2(axb, bin, diff);
    assign a_n = ~a;
    assign axb_n = ~axb;
    and_op a1(a_n, b, a_n_b);
    and_op a2(axb_n, bin, axb_n_bin);
    or_op  o1(a_n_b, axb_n_bin, bout);
endmodule