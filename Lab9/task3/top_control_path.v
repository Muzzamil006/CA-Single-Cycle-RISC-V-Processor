`timescale 1ns / 1ps
module top_control_path(
    input  wire        clk,
    input  wire        pbin,
    input  wire [15:0] physical_sw,
    output wire [15:0] physical_leds
);
    wire        rst_clean;
    wire [31:0] switch_data;
    reg  [31:0] led_write_data = 32'd0;

    debouncer rst_db (
        .clk(clk),
        .pbin(pbin),
        .pbout(rst_clean)
    );

    leds switch_reader (
        .clk(clk), .rst(rst_clean),
        .btns(16'd0),
        .writeData(32'd0),
        .writeEnable(1'b0),
        .readEnable(1'b1),
        .memAddress(30'd0),
        .switches(physical_sw),
        .readData(switch_data)
    );

    switches led_writer (
        .clk(clk), .rst(rst_clean),
        .writeData(led_write_data),
        .writeEnable(1'b1),
        .readEnable(1'b0), .memAddress(30'd0),
        .readData(),
        .leds(physical_leds)
    );

    reg [6:0] opcode_r = 7'd0;
    reg [2:0] funct3_r = 3'd0;
    reg [6:0] funct7_r = 7'd0;

    wire RegWrite, MemRead, MemWrite, ALUSrc, MemtoReg, Branch;
    wire [1:0] ALUOp;
    wire [3:0] ALUControl;

    MainControl main_ctrl (
        .opcode(opcode_r),
        .RegWrite(RegWrite),
        .ALUOp(ALUOp),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg),
        .Branch(Branch)
    );

    ALUControl alu_ctrl (
        .ALUOp(ALUOp),
        .funct3(funct3_r),
        .funct7(funct7_r),
        .ALUControl(ALUControl)
    );

    localparam READ   = 1'b0;
    localparam UPDATE = 1'b1;

    reg state = READ;

    always @(posedge clk) begin
        if (rst_clean) begin
            state          <= READ;
            opcode_r       <= 7'd0;
            funct3_r       <= 3'd0;
            funct7_r       <= 7'd0;
            led_write_data <= 32'd0;
        end else begin
            case (state)
                READ: begin
                    opcode_r <= switch_data[6:0];
                    funct3_r <= switch_data[9:7];
                    funct7_r <= {1'b0, switch_data[15:10]};
                    state    <= UPDATE;
                end
                UPDATE: begin
                    led_write_data <= {20'd0, ALUControl, ALUOp, Branch, MemtoReg,
                                       MemWrite, MemRead, ALUSrc, RegWrite};
                    state <= READ;
                end
            endcase
        end
    end
endmodule
