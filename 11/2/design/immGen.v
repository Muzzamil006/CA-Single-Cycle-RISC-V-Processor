`timescale 1ns / 1ps
module immGen(
    input  wire [31:0] instruction,
    output reg  [31:0] imm
);
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_I_ARTH = 7'b0010011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;

    always @(*) begin
        case (instruction[6:0])
            OP_LOAD,
            OP_I_ARTH: imm = {{20{instruction[31]}}, instruction[31:20]};
            OP_STORE:  imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            OP_BRANCH: imm = {{20{instruction[31]}}, instruction[31], instruction[7],
                              instruction[30:25], instruction[11:8]};
            default:   imm = 32'd0;
        endcase
    end
endmodule
