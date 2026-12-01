module water_led
#(
    parameter    CNT_Max = 25'd24_999_999
)
(
    input    wire   sys_clk,
    input    wire   sys_rst_n,

    output    wire  [3:0]  led_out
);

reg    [24:0]   cnt;
reg     cnt_flag;
reg    [3:0]    let_out_reg;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt <= 25'd0;
    else  if(cnt == CNT_Max)
    cnt <= 25'd0;
    else
    cnt <= 25'd1 + cnt;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt_flag <=1'b0;
    else  if(cnt == (CNT_Max-25'd1))
    cnt_flag <=1'b1;
    else
    cnt_flag <=1'b0;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    let_out_reg <= 4'b0001;
    else  if((let_out_reg == 4'b1000)&&(cnt_flag ==1'b1))
    let_out_reg <= 4'b0001;
    else  if(cnt_flag ==1'b1)
    let_out_reg <= let_out_reg << 1;
    else
    let_out_reg <= let_out_reg;

assign   led_out = ~let_out_reg;

endmodule
