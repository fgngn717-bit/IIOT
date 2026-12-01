module filp_flop
(
    input    wire  sys_clk   ,//输入时钟 即FPGA版中的晶振频率
    input    wire  sys_rst_n ,//复位信号分为同步复位与异步复位
    input    wire  key_in,

    output   reg    led_out
);

always@(posedge sys_clk or negedge  sys_rst_n )//加上为异步复位，不加为同步复位 posedge为选择时钟的上升沿 negedge为选择时钟的下降沿
   if(sys_rst_n == 1'b0)//这里选用的为异步复位同步释放
   led_out  <= 1'b0;
   else
	led_out <= key_in;//的巨人信号与输出信号不能反

endmodule