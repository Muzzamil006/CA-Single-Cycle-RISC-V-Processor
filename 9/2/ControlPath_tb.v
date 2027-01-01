`timescale 1ns / 1ps
module ControlPath_tb;
    reg  [6:0] opcode;
    reg  [2:0] funct3;
    reg  [6:0] funct7;
    wire RegWrite, MemRead, MemWrite, ALUSrc, MemtoReg, Branch;
    wire [1:0] ALUOp;
    wire [3:0] ALUControl;

    integer errors;

    MainControl main_ctrl(
        .opcode(opcode),
        .RegWrite(RegWrite),
        .ALUOp(ALUOp),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg),
        .Branch(Branch)
    );

    ALUControl alu_ctrl(
        .ALUOp(ALUOp),
        .funct3(funct3),
        .funct7(funct7),
        .ALUControl(ALUControl)
    );

    task check(
        input [6:0] op,
        input [2:0] f3,
        input [6:0] f7,
        input [5:0] exp_main,
        input [3:0] exp_alu
    );
        begin
            opcode = op;
            funct3 = f3;
            funct7 = f7;
            #10;
            if ({RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch} !== exp_main ||
                ALUControl !== exp_alu)
                errors = errors + 1;
        end
    endtask

    initial begin
        $dumpfile("ControlPath_tb.vcd");
        $dumpvars(0, ControlPath_tb);
        errors = 0;
        opcode = 7'b0;
        funct3 = 3'b0;
        funct7 = 7'b0;
        #10;

        // expected main = {RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch}
        check(7'b0110011, 3'b000, 7'b0000000, 6'b100000, 4'b0010); // ADD
        check(7'b0110011, 3'b000, 7'b0100000, 6'b100000, 4'b0110); // SUB
        check(7'b0110011, 3'b001, 7'b0000000, 6'b100000, 4'b0100); // SLL
        check(7'b0110011, 3'b101, 7'b0000000, 6'b100000, 4'b0101); // SRL
        check(7'b0110011, 3'b111, 7'b0000000, 6'b100000, 4'b0000); // AND
        check(7'b0110011, 3'b110, 7'b0000000, 6'b100000, 4'b0001); // OR
        check(7'b0110011, 3'b100, 7'b0000000, 6'b100000, 4'b0011); // XOR
        check(7'b0010011, 3'b000, 7'b0000000, 6'b110000, 4'b0010); // ADDI
        check(7'b0000011, 3'b010, 7'b0000000, 6'b111010, 4'b0010); // LW
        check(7'b0000011, 3'b001, 7'b0000000, 6'b111010, 4'b0010); // LH
        check(7'b0000011, 3'b000, 7'b0000000, 6'b111010, 4'b0010); // LB
        check(7'b0100011, 3'b010, 7'b0000000, 6'b010100, 4'b0010); // SW
        check(7'b0100011, 3'b001, 7'b0000000, 6'b010100, 4'b0010); // SH
        check(7'b0100011, 3'b000, 7'b0000000, 6'b010100, 4'b0010); // SB
        check(7'b1100011, 3'b000, 7'b0000000, 6'b000001, 4'b0110); // BEQ

        #10;
        $finish;
    end
endmodule
