module    inf_rcv
(
    input    wire          sys_clk    ,
    input    wire          sys_rst_n  ,
    input    wire          inf_in     ,

    output   reg  [19:0]   data       ,//要写入的数据   
    output   reg           repeat_en   //
);
parameter   IDIE      =    5'b0_0001,//起始位
            TIME_9MS  =    5'b0_0010,//判断是否下将位9MS
			ARBIT     =    5'b0_0100,//仲裁位，判断是否为数据位or重复发送位
			DATA      =    5'b0_1000,//数据位
			REPEAT    =    5'b1_0000;//重复发送 位
			
parameter  cnt_560us_min  =  19'd20_000    ,
		   cnt_560us_max  =  19'd35_000    ,
		   cnt_1_69ms_min =  19'd80_000    ,
		   cnt_1_69ms_max =  19'd90_000    ,
		   cnt_2_25ms_min =  19'd100_000   ,
		   cnt_2_25ms_max =  19'd125_000   ,
		   cnt_4_5ms_min  =  19'd175_000   ,
		   cnt_4_5ms_max  =  19'd275_000   ,
		   cnt_9ms_min    =  19'd400_000   ,
		   cnt_9ms_max    =  19'd490_000   ;
	
reg   [4:0]  state      ;
reg          inf_in_dly1;//同步延迟一个时间单位
reg          inf_in_dly2;      
wire          inf_in_fall;//检测下降沿
reg   [18:0] cnt        ;
wire         inf_in_rise;//检测上升沿
reg          flag_9ms   ;
reg          flag_4_5ms ;
reg   [5:0]  cnt_data   ;
reg          flag_560us ;
reg          flag_1_69ms;
reg   [31:0] data_reg   ;
reg          flag_2_25ms;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)
    state    <=   IDIE;
    else    case(state)
    IDIE:   if(inf_in_fall  ==  1'b1)
	        state  <=  TIME_9MS;
			else
			state  <=  IDIE;
	TIME_9MS:  if((inf_in_rise  ==  1'b1)&&(flag_9ms  ==  1'b1))
	           state   <=  ARBIT;//仲裁
	           else    if((inf_in_rise  ==  1'b1)&&(flag_9ms  ==  1'b0))
	           state  <=  IDIE;
	           else
	           state  <=  TIME_9MS;
	ARBIT:    if((inf_in_fall  ==  1'b1)&&(flag_2_25ms  ==  1'b1))
	          state  <=  REPEAT;
	          else    if((inf_in_fall  ==  1'b1)&&(flag_4_5ms  ==  1'b1))
	          state  <=  DATA;
	          else    if((inf_in_fall  ==  1'b1)&&((flag_4_5ms  ==  1'b0)&&(flag_2_25ms ==  1'b0)))
	          state  <=  IDIE;
	          else
			  state  <=  ARBIT;
	DATA:     if((inf_in_rise  ==  1'b1)&&(flag_560us  ==  1'b0))
	          state  <=  IDIE;
	          else   if((inf_in_fall  ==  1'b1)&&(flag_560us  ==  1'b0)&&(flag_1_69ms  ==  1'b0))
	          state  <=  IDIE;
	          else   if((inf_in_rise  ==  1'b1)&&(cnt_data ==  6'd32))
	          state  <=  IDIE;
	REPEAT:   if(inf_in_rise  ==  1'b1)
	          state  <=  IDIE;
	          else 
	          state  <=  REPEAT;
	default:state  <=  IDIE;
	endcase
	
always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)
    begin 
		inf_in_dly1  <=   1'b0;
		inf_in_dly2  <=   1'b0;
	end
	else
	begin
		inf_in_dly1  <=   inf_in;//延迟一排
		inf_in_dly2  <=   inf_in_dly1;//延迟两排
	end
	
assign    inf_in_fall  = (inf_in_dly1 == 1'b0)&&(inf_in_dly2 == 1'b1);
assign    inf_in_rise  = (inf_in_dly1 == 1'b1)&&(inf_in_dly2 == 1'b0);

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	cnt  <=  19'd0;
	else
		case(state)
		IDIE:  cnt  <=  19'd0;
		TIME_9MS:if((inf_in_rise ==  1'b1)&&(flag_9ms == 1'b1))
					cnt  <=  19'd0;
					else
					cnt  <=  cnt + 1'b1;
		ARBIT:   if((inf_in_fall ==  1'b1)&&((flag_4_5ms == 1'b1)||(flag_2_25ms == 1'b1)))
					cnt  <=  19'd0;
					else
					cnt  <=  cnt + 1'b1;
		DATA:   if((inf_in_rise ==  1'b1)&&(flag_560us == 1'b1))
					cnt  <=  19'd0;
				else    if((inf_in_fall ==  1'b1)&&((flag_1_69ms == 1'b1)||(flag_560us == 1'b1)))
					cnt  <=  19'd0;
				else
					cnt  <=  cnt + 1'b1;
		default:cnt  <=  19'd0;
    endcase

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	flag_9ms  <=  1'b0;
	else  if((state  ==  TIME_9MS)&&(cnt  >=  cnt_9ms_min)&&(cnt <= cnt_9ms_max))
	flag_9ms  <=  1'b1;
	else
	flag_9ms  <=  1'b0;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	flag_4_5ms  <=  1'b0;
	else  if((state  ==  ARBIT)&&(cnt  >=  cnt_4_5ms_min)&&(cnt <= cnt_4_5ms_max))
	flag_4_5ms  <=  1'b1;
	else
	flag_4_5ms  <=  1'b0;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	flag_560us  <=  1'b0;
	else  if((state  ==  DATA)&&(cnt  >=  cnt_560us_min)&&(cnt <= cnt_560us_max))
	flag_560us  <=  1'b1;
	else
	flag_560us  <=  1'b0;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	flag_1_69ms  <=  1'b0;
	else  if((state  ==  DATA)&&(cnt  >=  cnt_1_69ms_min)&&(cnt <= cnt_1_69ms_max))
	flag_1_69ms  <=  1'b1;
	else
	flag_1_69ms <=  1'b0;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	flag_2_25ms  <=  1'b0;
	else  if((state  ==  ARBIT)&&(cnt  >=  cnt_2_25ms_min)&&(cnt <= cnt_2_25ms_max))
	flag_2_25ms  <=  1'b1;
	else
	flag_2_25ms <=  1'b0;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	cnt_data  <=  6'd0;
	else   if((inf_in_rise  ==  1'b1)&&(cnt_data  ==  6'd32))
	cnt_data  <=  6'd0;
	else   if((inf_in_fall  ==1'b1)&&(state  ==  DATA))
	cnt_data  <=  cnt_data  +  1'b1;
	else
	cnt_data  <=  cnt_data;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
    data_reg  <=  32'd0;
	else    if((state  ==  DATA)&&(inf_in_fall == 1'b1)&&(flag_560us == 1'b1))
	data_reg[cnt_data]  <=  1'b0;
	else    if((state  ==  DATA)&&(inf_in_fall == 1'b1)&&(flag_1_69ms == 1'b1))
	data_reg[cnt_data]  <=  1'b1;
	else
	data_reg  <= data_reg;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	data  <=  20'd0;
	else    if((cnt_data == 6'd32)&&(~data_reg[23:16] == data_reg[31:24])&&(~data_reg[15:8] == data_reg[7:0]))
	data  <=  {12'b0,data_reg[23:16]};
	else
	data  <=  data;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  ==  1'b0)	
	repeat_en  <=  1'b0;
	else    if((state == REPEAT)&&(~data_reg[23:16] == data_reg[31:24]))
	repeat_en  <=  1'b1;
	else
	repeat_en  <=  1'b0;

endmodule