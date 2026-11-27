`timescale 1ns / 1ps
module full_adder(input a, input b, input cin, output sum, output cout);
    wire axb, ab, axb_cin;
    xor_op x1(a, b, axb);
    xor_op x2(axb, cin, sum);
    and_op a1(a, b, ab);
    and_op a2(axb, cin, axb_cin);
    or_op  o1(ab, axb_cin, cout);
endmodule