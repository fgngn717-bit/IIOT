`timescale   1ns/1ns
module   td_seg_595_static();
    reg    sys_clk;
    reg    sys_rst_n;

    wire   ds;
    wire   shcp;
    wire   stcp;
    wire    oe;
initial
    begin
    sys_clk = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1;
    end

always  #10  sys_clk = ~sys_clk;


seg_595_static  seg_595_static_inst
(        .sys_clk          (sys_clk),
        .sys_rst_n       (sys_rst_n),

        .ds       (ds),//串行数据输入
        .shcp       (shcp),//移位寄存器输入
        .stcp       (stcp),//存储寄存器    高电平写入
         .oe       (oe)//电源使能
);
endmodule



