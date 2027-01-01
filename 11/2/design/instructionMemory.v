`timescale 1ns / 1ps
module instructionMemory #(
    parameter OPERAND_LENGTH = 31,
    parameter MEM_FILE = "fsm_program.mem"
)(
    input  [OPERAND_LENGTH:0] instAddress,
    output reg [31:0] instruction
);
    reg [7:0] memory [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 8'h00;
        $readmemh(MEM_FILE, memory);
    end

    wire [5:0] word = instAddress[7:2];

    always @(*) begin
        instruction = {memory[{word, 2'd3}], memory[{word, 2'd2}],
                       memory[{word, 2'd1}], memory[{word, 2'd0}]};
    end
endmodule
