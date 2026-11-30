module fifo_dcfifo
(
    input    wire           wr_clk      ,  //写时钟输入
    input    wire           wr_req      ,  //写请求信号（高电平有效）
    input    wire  [7:0]    wr_data     ,  // 写入FIFO的数据（8位）
    input    wire           rd_clk      ,  // 读时钟输入
    input    wire           rd_req      ,  // 读请求信号（高电平有效）
 
    output    wire  [15:0]  rd_data     ,  // 从FIFO读取的数据（16位）
    output    wire          wr_empty    ,  // 写时钟域下的FIFO空标志
    output    wire          wr_full     ,  // 写时钟域下的FIFO满标志
    output    wire   [8:0]  wr_usedw    ,  // 写时钟域下的FIFO已用空间指示（9位）
    output    wire          rd_empty    ,  // 读时钟域下的FIFO空标志
    output    wire          rd_full     ,  // 读时钟域下的FIFO满标志
    output    wire   [7:0]  rd_usedw       // 读时钟域下的FIFO已用空间指示（8位）
);
 
// 双时钟FIFO实例化
// 使用Altera的DCFIFO（双时钟FIFO）IP核
// 配置为258x8写入位宽，128x16读取位宽的FIFO
dcfifo_258x8to128x16     dcfifo_258x8to128x16_inst 
(
    .data    ( wr_data   ),  // 写入FIFO的数据输入
    .rdclk   ( rd_clk   ),  // 读时钟输入
    .rdreq   (  rd_req  ),  // 读请求信号
    .wrclk   (  wr_clk  ),  // 写时钟输入
    .wrreq   (  wr_req  ),  // 写请求信号
 
    .q       ( rd_data  ),  // 读取FIFO的数据输出
    .rdempty ( rd_empty ),  // 读时钟域下的FIFO空标志
    .rdfull  ( rd_full  ),  // 读时钟域下的FIFO满标志
    .rdusedw ( rd_usedw ),  // 读时钟域下的FIFO已用空间指示
    .wrempty ( wr_empty ),  // 写时钟域下的FIFO空标志
    .wrfull  ( wr_full  ),  // 写时钟域下的FIFO满标志
    .wrusedw ( wr_usedw )   // 写时钟域下的FIFO已用空间指示
);
 
endmodule