module ram_ctrl
(
    input    wire    sys_clk      ,  // 系统时钟信号
    input    wire    sys_rst_n    ,  // 系统复位信号（低电平有效）
    input    wire    wr_flag      ,  // 写入信号，消抖后的信号
    input    wire    rd_flag      ,  // 读入信号，消抖后的信号

    output    reg          wr_en  ,  // 写入使能信号
    output    reg  [7:0]   addr   ,  // RAM地址信号
    output    wire [7:0]   wr_data,  // 写入RAM的数据
    output    reg          rd_en   // 读入使能信号

);// 功能：控制RAM的读写操作

parameter   cnt_max =  24'd9_999_999; 

reg       [23:0]       cnt   ;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)  
        cnt  <= 24'd0;
    else  if((cnt == cnt_max )||(wr_flag ==  1'b1)||(rd_flag ==  1'b1))  // 如果计数器达到最大值或写入，读入信号有效，计数器清零
        cnt  <= 24'd0;
    else  if(rd_en  ==  1'b1)  // 如果读使能有效，计数器递增
        cnt  <= cnt + 1'b1;

always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0) 
        wr_en  <=  1'b0;
    else  if(addr  == 8'd255)  // 如果地址达到最大值，写入使能信号无效
        wr_en  <=  1'b0;
    else  if(wr_flag == 1'b1)  // 如果写入信号有效，写入使能信号有效
        wr_en  <=  1'b1;

// 地址信号逻辑
always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
        addr  <=  8'd0;
    else  if((addr == 8'd255 && wr_en ==1'b1)||(addr == 8'd255 && cnt == cnt_max)||(wr_flag == 1'b1)||(rd_flag == 1'b1))  // 如果地址达到最大值且写入使能有效，或计数器达到最大值，或写入/读取信号有效，地址清零
        addr  <=  8'd0;
    else  if((wr_en == 1'b1)||(rd_en  == 1'b1 && cnt ==cnt_max))  // 如果写入使能有效或读使能有效且计数器达到最大值，地址递增
        addr  <=  addr + 1'b1;

// 写入数据逻辑
assign    wr_data  = (wr_en ==  1'b1) ? addr : 8'd0;  // 如果写入使能有效，写入数据为地址值，否则为0

// 读使能信号逻辑
always@(posedge  sys_clk  or  negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0) 
        rd_en  <=  1'b0;
    else  if(wr_flag  == 1'b1)  // 如果写入信号有效，读使能信号无效
        rd_en  <=  1'b0;
    else  if(rd_flag  == 1'b1)  // 如果读取信号有效，读使能信号有效
        rd_en  <=  1'b1;
    else
        rd_en  <=  rd_en;  // 保持当前状态

endmodule