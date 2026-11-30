module led_ctrl
(
    input    wire                 sys_clk     ,//系统时钟
    input    wire                 sys_rst_n   ,//全局复位
    input    wire                 key_flag_w  ,//流水灯
    input    wire                 key_flag_b  ,//呼吸灯
    input    wire   [7:0]         pi_data     ,//发送的数据
    input    wire   [3:0]         led_out_w   ,//
    input    wire   [3:0]         led_out_b   ,//

    output   reg  [3:0]           led         ,//当前灯的状态
    output   wire  [7:0]          po_data     ,//接受的数据
    output   wire                 po_flag      //接受or发送
);

reg    w_en    ;//流水灯使能信号
reg    b_en    ;//呼吸灯使能信号

always@(posedge    sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)
        w_en    <=  1'b0;
    else    if(key_flag_b  ==  1'b1)
        w_en    <=  1'b0;
    else    if(key_flag_w  ==  1'b1)
        w_en    <=  ~w_en;
 
always@(posedge    sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)
        b_en    <=  1'b0;
    else    if(key_flag_w  ==  1'b1)
        b_en    <=  1'b0;
    else    if(key_flag_b  ==  1'b1)
        b_en    <=  ~b_en;

always@(posedge    sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)
    led    <=   4'b1111;
    else    if(pi_data[0] == 1'b1)//最低位
    led    <=    led_out_w;
    else    if(pi_data[1] == 1'b1)//次低位
    led    <=    {led_out_b,led_out_b,led_out_b,led_out_b};
    else
    led    <=   4'b1111;

assign    po_data   =  {6'b000_000,b_en,w_en};

assign    po_flag   =  {key_flag_w  ||  key_flag_b};

endmodule