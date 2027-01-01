`timescale 1ns / 1ps
module instructionMemory_tb;
    localparam N = 38;

    reg  [31:0] instAddress = 32'd0;
    wire [31:0] instruction;
    reg  [31:0] expected [0:N-1];
    integer errors = 0;
    integer k;

    instructionMemory dut (
        .instAddress(instAddress),
        .instruction(instruction)
    );

    initial begin
        expected[0] = 32'h20000113;
        expected[1] = 32'h20000913;
        expected[2] = 32'h30000993;
        expected[3] = 32'h00092023;
        expected[4] = 32'h0009a283;
        expected[5] = 32'hfe028ee3;
        expected[6] = 32'h00028513;
        expected[7] = 32'h02400093;
        expected[8] = 32'h00000463;
        expected[9] = 32'hfe0006e3;
        expected[10] = 32'hff010113;
        expected[11] = 32'h00112623;
        expected[12] = 32'h00812423;
        expected[13] = 32'h00912223;
        expected[14] = 32'h00050413;
        expected[15] = 32'h20000493;
        expected[16] = 32'h0084a023;
        expected[17] = 32'h04c00093;
        expected[18] = 32'h02000663;
        expected[19] = 32'h00040663;
        expected[20] = 32'hfff40413;
        expected[21] = 32'hfe0006e3;
        expected[22] = 32'h00412483;
        expected[23] = 32'h00812403;
        expected[24] = 32'h00c12083;
        expected[25] = 32'h01010113;
        expected[26] = 32'h02400293;
        expected[27] = 32'hfa508ce3;
        expected[28] = 32'hf80008e3;
        expected[29] = 32'h32d00293;
        expected[30] = 32'h00c00313;
        expected[31] = 32'h006292b3;
        expected[32] = 32'hfff28293;
        expected[33] = 32'h00028463;
        expected[34] = 32'hfe000ce3;
        expected[35] = 32'h04c00313;
        expected[36] = 32'hfa608ee3;
        expected[37] = 32'hf60006e3;
    end

    initial begin
        $dumpfile("instructionMemory_tb.vcd");
        $dumpvars(0, instructionMemory_tb);
        #5;
        for (k = 0; k < N; k = k + 1) begin
            instAddress = k * 4;
            #5;
            if (instruction !== expected[k]) errors = errors + 1;
        end
        instAddress = N * 4;
        #5;
        if (instruction !== 32'd0) errors = errors + 1;
        instAddress = 32'd252;
        #5;
        if (instruction !== 32'd0) errors = errors + 1;
        #10;
        $finish;
    end
endmodule
