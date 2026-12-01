module  top_seg_595
(
    input    wire      sys_clk,
    input    wire     sys_rst_n,

    output    wire    ds,//
    output    wire    shcp,//
    output    wire    stcp,//
    output    wire    oe//电源使能
);
    wire    [19:0]   data;
    wire    [5:0]   point;
    wire    seg_en;
    wire    sign;

data_gen     data_gen_inst
(
    .sys_clk        (sys_clk),
    .sys_rst_n        (sys_rst_n),

    .data        (data),
    .point        (point),
    .seg_en        (seg_en),
    .sign        (sign)
);

seg_595_dynamic   seg_595_dynamic_inst
(
    .sys_clk       (sys_clk  ),
    .sys_rst_n     (sys_rst_n),
    .data          (data     ),
    .point         (point    ),
    .seg_en        (seg_en   ),
    .sign          (sign     ),
                    
        .ds       (ds),//串行数据输入
        .shcp       (shcp),//移位寄存器输入
        .stcp       (stcp),//存储寄存器    高电平写入
        .oe       (oe)//电源使能
);


endmodule