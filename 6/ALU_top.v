`timescale 1ns / 1ps
module ALU_top #(
    parameter DEBOUNCE_MAX = 1_000_000
)(
    input  wire        clk,
    input  wire        pbin,
    input  wire        pbnext,
    input  wire [15:0] physical_sw,
    output wire [15:0] physical_leds
);
    localparam [31:0] OPERAND_A = 32'h10101010;
    localparam [31:0] OPERAND_B = 32'h01010101;

    localparam SHOW_LOW  = 2'd0;
    localparam SHOW_HIGH = 2'd1;
    localparam SHOW_ZERO = 2'd2;

    wire        rst_clean;
    wire        next_clean;
    wire [31:0] switch_data;
    wire [31:0] alu_result;
    wire        alu_zero;
    reg  [31:0] led_write_data;
    reg  [1:0]  state = SHOW_LOW;
    reg         next_d = 1'b0;

    debouncer #(.COUNT_MAX(DEBOUNCE_MAX)) rst_db (
        .clk(clk),
        .pbin(pbin),
        .pbout(rst_clean)
    );

    debouncer #(.COUNT_MAX(DEBOUNCE_MAX)) next_db (
        .clk(clk),
        .pbin(pbnext),
        .pbout(next_clean)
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

    ALU u_alu (
        .A(OPERAND_A),
        .B(OPERAND_B),
        .ALUControl(switch_data[3:0]),
        .ALUResult(alu_result),
        .Zero(alu_zero)
    );

    switches led_writer (
        .clk(clk), .rst(rst_clean),
        .writeData(led_write_data),
        .writeEnable(1'b1),
        .readEnable(1'b0), .memAddress(30'd0),
        .readData(),
        .leds(physical_leds)
    );

    wire next_pulse = next_clean & ~next_d;

    always @(posedge clk) begin
        next_d <= next_clean;
        if (rst_clean)
            state <= SHOW_LOW;
        else if (next_pulse) begin
            case (state)
                SHOW_LOW:  state <= SHOW_HIGH;
                SHOW_HIGH: state <= SHOW_ZERO;
                SHOW_ZERO: state <= SHOW_LOW;
                default:   state <= SHOW_LOW;
            endcase
        end
    end

    always @(*) begin
        case (state)
            SHOW_LOW:  led_write_data = {16'd0, alu_result[15:0]};
            SHOW_HIGH: led_write_data = {16'd0, alu_result[31:16]};
            SHOW_ZERO: led_write_data = {31'd0, alu_zero};
            default:   led_write_data = 32'd0;
        endcase
    end
endmodule