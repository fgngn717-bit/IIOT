module fifo
(
    input    wire           sys_clk     ,//系统时钟
    input    wire  [7:0]    pi_data     ,//要写入FIFO的数据
    input    wire           rd_req      ,//写请求信号
    input    wire           wr_req      ,//读请求信号

    output    wire          empty       ,//空标志信号，高电平有效
    output    wire          full        ,//满标志信号，高电平有效
    output    wire  [7:0]   po_data     ,//读出数据
    output    wire  [7:0]   usedw       //在FIFO中存在的数据个数

);


scfifo_256x8    scfifo_256x8_inst 
(
      .clock (  sys_clk   ),
      .data  (  pi_data   ),
      .rdreq (  rd_req    ),
      .wrreq (  wr_req    ),
                
      .empty (  empty     ),
      .full  (  full      ),
      .q     (  po_data   ),
      .usedw (  usedw     )
);


endmodule