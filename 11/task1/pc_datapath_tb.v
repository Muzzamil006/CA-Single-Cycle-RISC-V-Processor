`timescale 1ns / 1ps
module pc_datapath_tb;
    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg         PCSrc = 1'b0;
    reg  [31:0] instruction = 32'd0;
    wire [31:0] pc, pc_plus4, branch_target, pc_next, imm;
    reg  [31:0] errors = 32'd0;
    reg  [31:0] pc_before;

    ProgramCounter pc_reg(.clk(clk), .rst(rst), .pc_next(pc_next), .pc(pc));
    pcAdder        pc_add(.pc(pc), .pc_plus4(pc_plus4));
    immGen         ig(.instruction(instruction), .imm(imm));
    branchAdder    br_add(.pc(pc), .imm(imm), .branch_target(branch_target));
    mux2           pc_mux(.d0(pc_plus4), .d1(branch_target), .sel(PCSrc), .y(pc_next));

    always #5 clk = ~clk;

    task check_imm(input [31:0] inst, input [31:0] expected);
        begin
            instruction = inst;
            #1;
            if (imm !== expected) errors = errors + 1;
        end
    endtask

    task step_and_check(input sel, input [31:0] expected);
        begin
            PCSrc = sel;
            @(posedge clk);
            #1;
            if (pc !== expected) errors = errors + 1;
        end
    endtask

    initial begin
        repeat (2) @(posedge clk);
        #1 rst = 1'b0;
        if (pc !== 32'd0) errors = errors + 1;

        instruction = 32'h00000013;
        step_and_check(1'b0, 32'd4);
        step_and_check(1'b0, 32'd8);
        step_and_check(1'b0, 32'd12);

        instruction = 32'hfe028ee3;
        #1;
        if (imm !== 32'hFFFFFFFE) errors = errors + 1;
        step_and_check(1'b1, 32'd8);

        instruction = 32'h00000463;
        #1;
        step_and_check(1'b1, 32'd16);

        instruction = 32'h00000013;
        step_and_check(1'b0, 32'd20);
        step_and_check(1'b0, 32'd24);

        check_imm(32'h20000113, 32'd512);
        check_imm(32'hff010113, 32'hFFFFFFF0);
        check_imm(32'h00c12083, 32'd12);
        check_imm(32'h00092023, 32'd0);
        check_imm(32'h00112623, 32'd12);
        check_imm(32'hfe112e23, 32'hFFFFFFFC);
        check_imm(32'hfe028ee3, 32'hFFFFFFFE);
        check_imm(32'h00000463, 32'd4);
        check_imm(32'hf80008e3, 32'hFFFFFFC8);
        check_imm(32'h7ff00093, 32'd2047);
        check_imm(32'h80000093, 32'hFFFFF800);

        #10;
        $finish;
    end
endmodule
