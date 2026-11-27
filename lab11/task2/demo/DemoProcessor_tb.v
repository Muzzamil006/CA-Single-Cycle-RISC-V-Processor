`timescale 1ns / 1ps
module DemoProcessor_tb;
    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [15:0] switches = 16'd0;
    wire [15:0] leds;
    wire [31:0] pc, instruction;
    reg  [31:0] errors = 32'd0;
    reg         done = 1'b0;

    TopLevelProcessor #(.MEM_FILE("demo_program.mem")) dut(
        .clk(clk),
        .rst(rst),
        .switches(switches),
        .leds(leds),
        .pc_out(pc),
        .instruction_out(instruction)
    );

    always #5 clk = ~clk;

    wire [6:0]  opcode = instruction[6:0];
    wire [4:0]  rd     = instruction[11:7];
    wire [2:0]  funct3 = instruction[14:12];
    wire [4:0]  rs1    = instruction[19:15];
    wire [4:0]  rs2    = instruction[24:20];
    wire [6:0]  funct7 = instruction[31:25];
    wire [31:0] imm        = dut.imm;
    wire [31:0] alu_result = dut.alu_result;
    wire [31:0] read_data1 = dut.read_data1;
    wire [31:0] read_data2 = dut.read_data2;
    wire [31:0] write_back = dut.write_back;
    wire        reg_write  = dut.reg_write;
    wire        alu_src    = dut.alu_src;
    wire        mem_read   = dut.mem_read;
    wire        mem_write  = dut.mem_write;
    wire        mem_to_reg = dut.mem_to_reg;
    wire        branch     = dut.branch;
    wire        pc_src     = dut.pc_src;
    wire [1:0]  alu_op     = dut.alu_op;
    wire [3:0]  alu_control = dut.alu_control;

    reg [63:0] inst_type;
    always @(*) begin
        case (opcode)
            7'b0110011: inst_type = "R-type";
            7'b0010011: inst_type = "I-type";
            7'b0000011: inst_type = "I-load";
            7'b0100011: inst_type = "S-store";
            7'b1100011: inst_type = "B-branch";
            default:    inst_type = "unknown";
        endcase
    end

    task check_reg(input integer idx, input [31:0] expected);
        begin
            if (dut.rf.regs[idx] !== expected) errors = errors + 1;
        end
    endtask

    task check_mem(input integer word, input [31:0] expected);
        begin
            if (dut.mem_sys.dmem.mem[word] !== expected) errors = errors + 1;
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;

        repeat (40) @(posedge clk);
        #1;
        if (pc !== 32'd72) errors = errors + 1;

        check_reg(1, 32'd5);
        check_reg(2, 32'd3);
        check_reg(3, 32'd8);
        check_reg(4, 32'd2);
        check_reg(5, 32'd1);
        check_reg(6, 32'd7);
        check_reg(7, 32'd6);
        check_reg(8, 32'd40);
        check_reg(9, 32'd5);
        check_reg(10, 32'd8);
        check_reg(11, 32'd40);
        check_reg(12, 32'd0);
        check_reg(13, 32'd1);
        check_mem(4, 32'd8);
        check_mem(5, 32'd40);
        if (leds !== 16'd8) errors = errors + 1;

        done = 1'b1;
        #20 $finish;
    end
endmodule
