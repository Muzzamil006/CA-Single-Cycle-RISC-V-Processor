`timescale 1ns / 1ps
module TopLevelProcessor #(
    parameter MEM_FILE = "fsm_program.mem"
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] switches,
    output wire [15:0] leds,
    output wire [31:0] pc_out,
    output wire [31:0] instruction_out,
    output wire [31:0] write_back_out
);
    wire [31:0] pc, pc_plus4, branch_target, pc_next;
    wire [31:0] instruction;
    wire [31:0] imm;
    wire [31:0] read_data1, read_data2;
    wire [31:0] alu_b, alu_result;
    wire [31:0] mem_read_data, write_back;
    wire [3:0]  alu_control;
    wire [1:0]  alu_op;
    wire        reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch;
    wire        zero, less, pc_src;
    reg         branch_taken;

    // Branch condition chosen by funct3: beq (000), bne (001), blt (100)
    always @(*) begin
        case (instruction[14:12])
            3'b000:  branch_taken = zero;
            3'b001:  branch_taken = ~zero;
            3'b100:  branch_taken = less;
            default: branch_taken = 1'b0;
        endcase
    end

    assign pc_src = branch & branch_taken;

    ProgramCounter pc_reg(
        .clk(clk), .rst(rst), .pc_next(pc_next), .pc(pc)
    );

    pcAdder pc_add(.pc(pc), .pc_plus4(pc_plus4));

    branchAdder br_add(.pc(pc), .imm(imm), .branch_target(branch_target));

    mux2 pc_mux(.d0(pc_plus4), .d1(branch_target), .sel(pc_src), .y(pc_next));

    instructionMemory #(.MEM_FILE(MEM_FILE)) imem(
        .instAddress(pc), .instruction(instruction)
    );

    MainControl main_ctrl(
        .opcode(instruction[6:0]),
        .RegWrite(reg_write),
        .ALUOp(alu_op),
        .MemRead(mem_read),
        .MemWrite(mem_write),
        .ALUSrc(alu_src),
        .MemtoReg(mem_to_reg),
        .Branch(branch)
    );

    ALUControl alu_ctrl(
        .ALUOp(alu_op),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .ALUControl(alu_control)
    );

    RegisterFile rf(
        .clk(clk),
        .rst(rst),
        .WriteEnable(reg_write),
        .rs1(instruction[19:15]),
        .rs2(instruction[24:20]),
        .rd(instruction[11:7]),
        .WriteData(write_back),
        .ReadData1(read_data1),
        .ReadData2(read_data2)
    );

    immGen imm_gen(.instruction(instruction), .imm(imm));

    mux2 alu_src_mux(.d0(read_data2), .d1(imm), .sel(alu_src), .y(alu_b));

    ALU alu(
        .A(read_data1),
        .B(alu_b),
        .ALUControl(alu_control),
        .ALUResult(alu_result),
        .Zero(zero),
        .Less(less)
    );

    MemorySystem mem_sys(
        .clk(clk),
        .rst(rst),
        .address(alu_result),
        .readEnable(mem_read),
        .writeEnable(mem_write),
        .writeData(read_data2),
        .switches(switches),
        .readData(mem_read_data),
        .leds(leds)
    );

    mux2 mem_to_reg_mux(.d0(alu_result), .d1(mem_read_data), .sel(mem_to_reg), .y(write_back));

    assign pc_out = pc;
    assign instruction_out = instruction;
    assign write_back_out = write_back;
endmodule
