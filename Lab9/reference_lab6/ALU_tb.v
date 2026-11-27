`timescale 1ns / 1ps

module ALU_tb;
    reg  [31:0] A, B;
    reg  [3:0]  ALUControl;
    wire [31:0] ALUResult;
    wire        Zero;

    reg [31:0] expected;
    reg        expected_zero;
    integer    errors;
    integer    i, j;
    reg        done;

    localparam AND_OP = 4'b0000;
    localparam OR_OP  = 4'b0001;
    localparam ADD_OP = 4'b0010;
    localparam XOR_OP = 4'b0011;
    localparam SLL_OP = 4'b0100;
    localparam SRL_OP = 4'b0101;
    localparam SUB_OP = 4'b0110;

    ALU dut(.A(A), .B(B), .ALUControl(ALUControl), .ALUResult(ALUResult), .Zero(Zero));

    function [31:0] model(input [31:0] a, input [31:0] b, input [3:0] c);
        case (c)
            AND_OP:  model = a & b;
            OR_OP:   model = a | b;
            ADD_OP:  model = a + b;
            XOR_OP:  model = a ^ b;
            SUB_OP:  model = a - b;
            SLL_OP:  model = a << b[4:0];
            SRL_OP:  model = a >> b[4:0];
            default: model = 32'b0;
        endcase
    endfunction

    task apply(input [31:0] a, input [31:0] b, input [3:0] c);
        begin
            A = a;
            B = b;
            ALUControl = c;
            expected = model(a, b, c);
            expected_zero = (expected == 32'b0);
            #10;
            if (ALUResult !== expected || Zero !== expected_zero)
                errors = errors + 1;
        end
    endtask

    initial begin
        errors = 0;
        done = 0;
        A = 0;
        B = 0;
        ALUControl = 0;
        expected = 32'b0;
        expected_zero = 1'b1;
        #10;

        apply(32'h10101010, 32'h01010101, AND_OP);
        apply(32'h10101010, 32'h01010101, OR_OP);
        apply(32'h10101010, 32'h01010101, ADD_OP);
        apply(32'h10101010, 32'h01010101, XOR_OP);
        apply(32'h10101010, 32'h01010101, SUB_OP);
        apply(32'h10101010, 32'h00000004, SLL_OP);
        apply(32'h10101010, 32'h00000004, SRL_OP);

        apply(32'h0000000F, 32'h0000000F, SUB_OP);
        apply(32'hFFFFFFFF, 32'h00000001, ADD_OP);
        apply(32'h00000000, 32'h00000001, SUB_OP);
        apply(32'h80000000, 32'h80000000, ADD_OP);
        apply(32'hFFFFFFFF, 32'hFFFFFFFF, AND_OP);
        apply(32'hAAAAAAAA, 32'h55555555, OR_OP);
        apply(32'hAAAAAAAA, 32'hAAAAAAAA, XOR_OP);
        apply(32'h00000001, 32'h0000001F, SLL_OP);
        apply(32'h80000000, 32'h0000001F, SRL_OP);
        apply(32'hDEADBEEF, 32'h00000000, SLL_OP);
        apply(32'hDEADBEEF, 32'h00000020, SRL_OP);
        apply(32'h12345678, 32'h12345678, 4'b1111);

        for (i = 0; i < 7; i = i + 1) begin
            for (j = 0; j < 100; j = j + 1) begin
                case (i)
                    0: apply($urandom, $urandom, AND_OP);
                    1: apply($urandom, $urandom, OR_OP);
                    2: apply($urandom, $urandom, ADD_OP);
                    3: apply($urandom, $urandom, XOR_OP);
                    4: apply($urandom, $urandom, SUB_OP);
                    5: apply($urandom, $urandom, SLL_OP);
                    6: apply($urandom, $urandom, SRL_OP);
                endcase
            end
        end

        done = 1;
        #10;
        $finish;
    end
endmodule