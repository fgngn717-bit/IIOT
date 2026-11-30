module data_gen
#(
     parameter  cnt_max =23'd4999_999,//100ms最大计数值
     parameter  data_max = 20'd999_999//显示的最大数据
)
(
    input   wire    sys_clk,    
    input   wire    sys_rst_n,

    output   reg    [19:0]   data,   //显示的数
    output   wire   [5:0]    point, //数码管的位置
    output   reg     seg_en,       //使能信号
    output   wire     sign        //符号位"—"
);

reg   [22:0]   cnt_100ms;      //4999999在2进制中位23位
reg        cnt_flag;

assign    point = 6'b000_000;   //不显示小数
assign    sign  = 1'b0;   //不显示负号

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt_100ms <=  23'b0;
    else if(cnt_100ms == cnt_max)
    cnt_100ms <=  23'b0;
    else
    cnt_100ms <= cnt_100ms + 1'b1;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt_flag <=  1'b0;
    else if(cnt_100ms == cnt_max - 1'b1)
    cnt_flag <=  1'b1;
    else
    cnt_flag <=  1'b0;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    data <=  20'b0;
    else if((data == data_max)&&(cnt_flag == 1'b1))
    data <=  20'b0;
    else  if(cnt_flag == 1'b1)
    data <= data + 1'b1;
    else
    data <= data;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    seg_en  <= 1'b0;
    else
    seg_en  <= 1'b1;

endmodule