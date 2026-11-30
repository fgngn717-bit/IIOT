module rom
(
    input    wire    sys_clk  ,
    input    wire    sys_rst_n,
    input    wire    key1     ,
    input    wire    key2     ,

    output    wire    ds  ,
    output    wire    stcp,
    output    wire    shcp,
    output    wire    oe  
);

wire    [7:0]   addr      ;
wire    [7:0]   data      ;
wire       key1_flag      ;
wire       key2_flag      ;

key_filter     key_filter_inst1
(
     .sys_clk     (sys_clk),
     .sys_rst_n   (sys_rst_n),
     .key_in      (key1),

     .key_flag    (key1_flag)
);

key_filter     key_filter_inst2
(
     .sys_clk     (sys_clk  ),
     .sys_rst_n   (sys_rst_n),
     .key_in      (key2),

     .key_flag    (key2_flag)
);

rom_ctrl    rom_ctrl_inst
(
    .sys_clk   (sys_clk  ),
    .sys_rst_n (sys_rst_n),
    .key1      (key1     ),
    .key2      (key2     ),

    .addr      (addr     )
);

rom_256x8  rom_256x8_inst 
(
    .address    (addr     ),
    .clock      (sys_clk  ),
    .q          (data     )
);

seg_595_dynamic      seg_595_dynamic_inst
(
    .sys_clk      (sys_clk  ),
    .sys_rst_n    (sys_rst_n),
    .data         ({12'b0,data}),
    .point        (6'b000_000),
    .seg_en       (1'b0),
    .sign         (1'b1),

    .ds           (ds  ),//串行数据输入
    .shcp         (shcp),//移位寄存器输入
    .stcp         (stcp),//存储寄存器    高电平写入
    .oe           (oe  )//电源使能
);

endmodule