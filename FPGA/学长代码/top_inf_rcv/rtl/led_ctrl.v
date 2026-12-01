module led_ctrl
(
	input    wire       sys_clk   ,
	input    wire       sys_rst_n ,
	input    wire       repeat_en ,//重复位使能信号

	output   reg        led       //小灯
);

parameter  cnt_max = 22'd2500_000;

reg           repeat_en_d1    ;//延迟一拍
reg           repeat_en_d2    ;//延迟两拍
wire          repeat_en_rise  ;//检测上升沿
reg    [21:0] cnt             ;//2500_000

always@(posedge  sys_clk  or  negedge  sys_rst_n)
	if(sys_rst_n  ==  1'b0)
		begin
		repeat_en_d1  <=  1'b0;
		repeat_en_d2  <=  1'b0;
		end
	else
		begin
		repeat_en_d1  <=  repeat_en;
		repeat_en_d2  <=  repeat_en_d1;
		end

assign   repeat_en_rise = (repeat_en_d1 == 1'b1)&&(repeat_en_d2 == 1'b0);

always@(posedge  sys_clk  or  negedge  sys_rst_n)
	if(sys_rst_n  ==  1'b0)
	cnt  <=  22'd0;
	else    if(repeat_en_rise == 1'b1)
	cnt  <=  cnt_max;
	else    if(cnt  >  1'b0)
	cnt  <=  cnt - 1'b1;
	else
	cnt  <=  22'd0;
	
always@(posedge  sys_clk  or  negedge  sys_rst_n)
	if(sys_rst_n  ==  1'b0)	
	led  <=  1'b1;
	else    if(cnt > 1'b0)
	led  <=  1'b0;
	else
	led  <=  1'b1;
	


endmodule