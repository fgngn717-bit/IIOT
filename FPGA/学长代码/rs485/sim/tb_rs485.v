`timescale   1ns/1ns
module   tb_rs485();

reg           sys_clk    ;
reg           sys_rst_n  ;
reg           key_in_w   ;
reg           key_in_b   ;
reg           rx         ;

wire          tx         ;
wire          re         ;
wire    [3:0]      led   ;

initial
    begin
    sys_clk  =  1'b1;
    sys_rst_n   <=  1'b0;
    key_in_w    <=  1'b1;
    key_in_b    <=  1'b1;
    #20
    sys_rst_n   <=  1'b1;
    //流水灯
    #2000000   key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #200       key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    //呼吸灯
    #2000000   key_in_b   <= 1'b0;
    #20        key_in_b   <= 1'b1;
    #20        key_in_b   <= 1'b0;
    #20        key_in_b   <= 1'b1;
    #20        key_in_b   <= 1'b0;//前抖动
    #200       key_in_b   <= 1'b1;
    #20        key_in_b   <= 1'b0;
    #20        key_in_b   <= 1'b1;
    #20        key_in_b   <= 1'b0;
    #20        key_in_b   <= 1'b1;
    //流水灯
    #2000000   key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #200       key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    #20        key_in_w   <= 1'b0;
    #20        key_in_w   <= 1'b1;
    end

always   #10    sys_clk  =  ~sys_clk  ;//50MHZ

//控制板
rs485    rs485_inst0
(
    .sys_clk           (sys_clk  ),
    .sys_rst_n         (sys_rst_n),
    .key_in_w          (key_in_w ),
    .key_in_b          (key_in_b ),
    .rx                (),

    .tx                (tx),
    .re                (re),
    .led               ()
);
//被控板
rs485    rs485_inst1
(
    .sys_clk           (sys_clk  ),
    .sys_rst_n         (sys_rst_n),
    .key_in_w          (key_in_w ),
    .key_in_b          (key_in_b ),
    .rx                (tx),

    .tx                (),
    .re                (),
    .led               (led)
);


endmodule