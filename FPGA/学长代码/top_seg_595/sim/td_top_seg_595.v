`timescale      1ns/1ns
module   td_top_seg_595();

wire    ds;
wire    shcp;
wire    stcp;
wire    oe;

reg      sys_clk;
reg     sys_rst_n;

initial
    begin
    sys_clk = 1'b1;
    sys_rst_n <= 1'b0;
    #100
    sys_rst_n <= 1'b1;
    end

always  #10  sys_clk = ~sys_clk;

defparam   top_seg_595_inst.seg_595_dynamic_inst.seg_dynamic_inst.cnt_max  = 19;
defparam   top_seg_595_inst.data_gen_inst.cnt_max  = 49;

top_seg_595   top_seg_595_inst
(
    .sys_clk        (sys_clk),
    .sys_rst_n        (sys_rst_n),

        .ds       (ds),//串行数据输入
        .shcp       (shcp),//移位寄存器输入
        .stcp       (stcp),//存储寄存器    高电平写入
        .oe       (oe)//电源使能
);

endmodule