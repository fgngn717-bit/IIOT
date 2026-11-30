module key_filter
#(
   parameter  CNT_Max =20'd999_999
)
(
     input   wire    sys_clk,
     input   wire    sys_rst_n,
     input   wire    key_in,

     output    reg    key_flag
);
reg     [19:0]     cnt;

always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n  ==1'b0)
    cnt <= 20'd0;
    else   if(key_in==1'b1)
     cnt <= 20'd0;
     else  if(cnt  ==  CNT_Max)
     cnt <= CNT_Max;
     else
     cnt   <=cnt + 20'd1;

always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n  ==1'b0)
    key_flag  <= 1'b0;
    else  if(cnt  ==  (CNT_Max-20'd1))
    key_flag  <= 1'b1;
    else
    key_flag  <= 1'b0;




endmodule