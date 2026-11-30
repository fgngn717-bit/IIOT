`timescale    1ns/1ns
module td_fifo_dcfifo();

reg         sys_clk       ;
reg         sys_rst_n     ;
reg  [7:0]  pi_data       ;
reg         rd_req        ;
reg         wr_req        ;
reg  [1:0]  cnt           ;

wire        empty         ;
wire        full          ;
wire        po_data       ;
wire        usedw         ;

initial
    begin
    sys_clk  = 1'b1;
    sys_rst_n  <=  1'b0;
    #20
    sys_rst_n  <=  1'b1;
    end

always  #10   sys_clk  =  ~sys_clk;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt  <=  2'd0;
    else  if(cnt  ==  2'd3)
    cnt  <=  2'd0;
    else
    cnt  <=  cnt + 1'b1;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    wr_req  <=  1'b0;
    else  if(cnt == 2'd0 && rd_req ==1'b0)
    wr_req  <=  1'b1;
    else
    wr_req  <=  1'b0;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    pi_data  <=  8'd0;
    else  if(pi_data == 8'd255 && wr_req  == 1'b1)
    pi_data  <=  8'd0;
    else  if(wr_req == 1'b1)
    pi_data  <=  pi_data + 1'b1;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    rd_req  <=  1'b0;
    else  if(full == 1'b1)
    rd_req  <=  1'b1;
    else  if(empty == 1'b1)
    rd_req  <=  1'b0;


fifo    fifo_inst
(
    .sys_clk          (sys_clk),//系统时钟
    .pi_data          (pi_data),//要写入FIFO的数据
    .rd_req           (rd_req ),//写请求信号
    .wr_req           (wr_req ),//读请求信号
                       
    .empty            (empty  ),//空标志信号，高电平有效
    .full             (full   ),//满标志信号，高电平有效
    .po_data          (po_data),//读出数据
    .usedw            (usedw  )//在FIFO中存在的数据个数

);


endmodule