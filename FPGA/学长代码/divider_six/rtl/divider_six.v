module divider_six
(
    input   wire        sys_clk,
    input   wire         sys_rst_n,


//    output    reg    clk_out
    output    reg    clk_flag
);

reg [2:0]    cnt;

/*always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n  == 1'b0)
    cnt <= 2'd0;
    else  if(cnt ==2'd2)
    cnt  <=2'd0;
    else
    cnt <= cnt+ 2'd1;

always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n == 1'b0)
     clk_out <= 2'b0;  //赋clk_out初值
    else  if(cnt ==2'd2)
    clk_out <= ~clk_out;//反转
    else
    clk_out <= clk_out;//保持当前状态*/
//高频会出错
always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n  == 1'b0)
    cnt <= 3'd0;
    else  if(cnt ==3'd5)
    cnt  <=3'd0;
    else
    cnt <= cnt+ 3'd1;

always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n == 1'b0)
     clk_flag <= 1'b0;  //赋clk_out初值
    else  if(cnt ==3'd4)
    clk_flag <= 1'b1;//反转
    else
    clk_flag <= 1'b0;


endmodule