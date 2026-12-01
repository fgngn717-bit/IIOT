module   top_inf_rcv
(
    input    wire          sys_clk    ,
    input    wire          sys_rst_n  ,
    input    wire          inf_in     ,

    output    wire         ds         ,
    output    wire         shcp       ,
    output    wire         stcp       ,
    output    wire         oe         ,
    output    wire         led        
);

wire   [19:0]     data       ;
wire              repeat_en  ;


inf_rcv   inf_rcv_inst
(
    .sys_clk        (sys_clk  ),
    .sys_rst_n      (sys_rst_n),
    .inf_in         (inf_in   ),

    .data           (data     ),//要写入的数据   
    .repeat_en      (repeat_en) //
);

seg_595_dynamic  seg_595_dynamic_inst
(
    .sys_clk      (sys_clk  ),   
    .sys_rst_n    (sys_rst_n), 
    .data         (data     ),
    .point        (6'b000_000),
    .seg_en       (1'b0),
    .sign         (1'b0),

    .ds           (ds  ),
    .shcp         (shcp),
    .stcp         (stcp), 
    .oe           (oe  )
);

led_ctrl   led_ctrl_inst
(
	.sys_clk       (sys_clk  ),
	.sys_rst_n     (sys_rst_n),
	.repeat_en     (repeat_en),//重复位使能信号

	.led           (led      )//小灯
);

endmodule