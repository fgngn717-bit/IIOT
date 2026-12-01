`timescale    1ns/1ns
module   td_rom();

reg    sys_clk  ;
reg    sys_rst_n;
reg    key1     ;
reg    key2     ;

wire    ds      ;
wire    stcp    ;
wire    shcp    ;
wire    oe      ;

initial
    begin
    sys_clk = 1'b1 ;
    sys_rst_n <=  1'b0;
    key1  <= 1'b0;
    key2  <= 1'b0;
    #30
    sys_rst_n <=  1'b1;
    #70000      //256 x 1000 x 20 =51200为一个周期,大于即可
//key1
    key1    <=   1'b0;
    #20
    key1    <=   1'b1;
    #20
    key1    <=   1'b0;
    #20
    key1    <=   1'b1;
    #20
    key1    <=   1'b0;
    #200
    key1    <=   1'b1;
    #20
    key1    <=   1'b0;
    #20
    key1    <=   1'b1;
    #20
    key1    <=   1'b0;
    #20
    key1    <=   1'b1;
//key2
    #20000
    key2    <=   1'b0;
    #20
    key2    <=   1'b1;
    #20
    key2    <=   1'b0;
    #20
    key2    <=   1'b1;
    #20
    key2    <=   1'b0;
    #200
    key2    <=   1'b1;
    #20
    key2    <=   1'b0;
    #20
    key2    <=   1'b1;
    #20
    key2    <=   1'b0;
    #20
    key2    <=   1'b1;
//key2

    end

always #10 sys_clk = ~sys_clk;

rom    rom_inst
(
    .sys_clk       (sys_clk  ),
    .sys_rst_n     (sys_rst_n),
    .key1          (key1     ),
    .key2          (key2     ),
                    
    .ds            (ds       ),
    .stcp          (stcp     ),
    .shcp          (shcp     ),
    .oe            (oe  )
);


endmodule