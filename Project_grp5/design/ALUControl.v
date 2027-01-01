`timescale 1ns / 1ps
module ALUControl(
    input  [1:0] ALUOp,
    input  [2:0] funct3,
    input  [6:0] funct7,
    output reg [3:0] ALUControl
);
    localparam AND_OP = 4'b0000;
    localparam OR_OP  = 4'b0001;
    localparam ADD_OP = 4'b0010;
    localparam XOR_OP = 4'b0011;
    localparam SLL_OP = 4'b0100;
    localparam SRL_OP = 4'b0101;
    localparam SUB_OP = 4'b0110;

    always @(*) begin
        case (ALUOp)
            2'b00: ALUControl = ADD_OP;
            2'b01: ALUControl = SUB_OP;
            2'b10: begin
                case (funct3)
                    3'b000:  ALUControl = funct7[5] ? SUB_OP : ADD_OP;
                    3'b001:  ALUControl = SLL_OP;
                    3'b101:  ALUControl = SRL_OP;
                    3'b111:  ALUControl = AND_OP;
                    3'b110:  ALUControl = OR_OP;
                    3'b100:  ALUControl = XOR_OP;
                    default: ALUControl = ADD_OP;
                endcase
            end
            2'b11: begin
                // I-type arithmetic: funct7 is part of the immediate, so it is ignored
                case (funct3)
                    3'b000:  ALUControl = ADD_OP;   // addi
                    3'b111:  ALUControl = AND_OP;   // andi
                    3'b110:  ALUControl = OR_OP;    // ori
                    default: ALUControl = ADD_OP;
                endcase
            end
            default: ALUControl = ADD_OP;
        endcase
    end
endmodule
