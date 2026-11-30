module beep
#(
     parameter  cnt_max = 25'd24999999,
     parameter  Do  =  18'd190839,
     parameter  Re  =  18'd170067,
     parameter  Mi  =  18'd151514,
     parameter  Fa  =  18'd143265,
     parameter  So  =  18'd127550,
     parameter  La  =  18'd113635,
     parameter  Xi  =  18'd101213
)
(
     input   wire   sys_clk,
     input   wire    sys_rst_n,

     output    reg    beep
);
reg     [24:0]    cnt  ;
reg     [2:0]     cnt_500ms;
reg     [17:0]    freq_cnt;
reg     [17:0]    freq_data;
wire     [16:0]     duty_data;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt <= 25'd0;
    else  if(cnt == cnt_max)
    cnt <= 25'd0;
    else
    cnt <= cnt+25'd1;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt_500ms <=3'd0;
    else  if((cnt_500ms == 3'd6)&&(cnt == cnt_max))
    cnt_500ms <= 3'd0;
    else  if(cnt == cnt_max)
    cnt_500ms <= cnt_500ms +3'd1;
    else
    cnt_500ms <= cnt_500ms;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    freq_cnt <= 18'd0;
    else  if((freq_cnt == freq_data)||(cnt == cnt_max))
    freq_cnt <= 18'd0;
    else
    freq_cnt <= freq_cnt +1'b1;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    freq_data <= Do;
    else  case(cnt_500ms)
    3'd0: 
    freq_data <= Do;
    3'd1: 
    freq_data <= Re;
    3'd2:
    freq_data <= Mi;
    3'd3: 
    freq_data <= Fa;
    3'd4: 
    freq_data <= So;
    3'd5: 
    freq_data <= La;
    3'd6: 
    freq_data <= Xi;
    default:freq_data <= Do;
    endcase

assign duty_data = freq_data >> 1;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    beep <= 1'b0;
    else  if(freq_cnt >=duty_data)
    beep <= 1'b1;
    else
    beep <= 1'b0;

endmodule








