module AddressDecoder(
    input [9:0] address,
    input readEnable,
    input writeEnable,
    output DataMemWrite,
    output DataMemRead,
    output LEDWrite,
    output SwitchReadEnable
);
    wire DataMemSelect = ~address[9];
    wire LEDSelect     =  address[9] & ~address[8];
    wire SwitchSelect  =  address[9] &  address[8];

    assign DataMemWrite     = DataMemSelect & writeEnable;
    assign DataMemRead      = DataMemSelect & readEnable;
    assign LEDWrite         = LEDSelect     & writeEnable;
    assign SwitchReadEnable = SwitchSelect  & readEnable;
endmodule
