`timescale 1ns / 1ps
module ALU(
    input  [31:0] A,
    input  [31:0] B,
    input  [3:0]  ALUControl,
    output [31:0] ALUResult,
    output Zero,
    output Less      // signed A < B, valid when ALUControl = SUB (used by blt)
);
    wire [31:0] slice_result;
    wire [32:0] carry;
    wire [32:0] borrow;
    wire [31:0] sll_result;
    wire [31:0] srl_result;

    assign carry[0]  = 1'b0;
    assign borrow[0] = 1'b0;

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : bit_slice
            alu_1bit alu_bit(
                .a(A[i]),
                .b(B[i]),
                .cin(carry[i]),
                .bin(borrow[i]),
                .op(ALUControl[2:0]),
                .result(slice_result[i]),
                .cout(carry[i+1]),
                .bout(borrow[i+1])
            );
        end
    endgenerate

    sll_32 u_sll(A, B[4:0], sll_result);
    srl_32 u_srl(A, B[4:0], srl_result);

    mux_result_32 u_mux(
        .slice_result(slice_result),
        .sll_result(sll_result),
        .srl_result(srl_result),
        .sel(ALUControl),
        .y(ALUResult)
    );

    assign Zero = (ALUResult == 32'b0);

    // Signed less-than from the subtraction A - B.
    // If the signs differ, A is smaller exactly when A is negative.
    // If the signs are equal, A - B cannot overflow, so the sign of the result decides.
    assign Less = (A[31] ^ B[31]) ? A[31] : ALUResult[31];
endmodule