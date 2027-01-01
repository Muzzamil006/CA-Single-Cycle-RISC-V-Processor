`timescale 1ns / 1ps
module alu_1bit(
    input a,
    input b,
    input cin,
    input bin,
    input [2:0] op,
    output result,
    output cout,
    output bout
);
    wire r_and, r_or, r_xor, r_add, r_sub;

    and_op          u_and(a, b, r_and);
    or_op           u_or(a, b, r_or);
    xor_op          u_xor(a, b, r_xor);
    full_adder      u_add(a, b, cin, r_add, cout);
    full_subtractor u_sub(a, b, bin, r_sub, bout);

    mux8_1bit u_mux(
        .d0(r_and), .d1(r_or), .d2(r_add), .d3(r_xor),
        .d4(1'b0),  .d5(1'b0), .d6(r_sub), .d7(1'b0),
        .sel(op),
        .y(result)
    );
endmodule