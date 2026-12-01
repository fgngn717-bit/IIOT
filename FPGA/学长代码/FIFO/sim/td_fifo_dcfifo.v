`timescale 1ns/1ns

module tb_fifo_dcfifo();

// 定义寄存器类型的输入信号
reg wr_clk;         // 写时钟信号
reg wr_req;         // 写请求信号
reg [7:0] wr_data;  // 写入FIFO的数据
reg rd_clk;         // 读时钟信号
reg rd_req;         // 读请求信号
reg sys_rst_n;      // 系统复位信号（低电平有效）
reg [1:0] cnt;      // 计数器，用于控制写请求信号的生成
reg wr_full_reg0;   // 用于检测FIFO写满状态的寄存器
reg wr_full_reg1;   // 用于检测FIFO写满状态的寄存器

// 定义线网类型的输出信号
wire [15:0] rd_data; // 从FIFO读取的数据
wire wr_empty;       // 写时钟域下的FIFO空标志
wire wr_full;        // 写时钟域下的FIFO满标志
wire [8:0] wr_usedw; // 写时钟域下的FIFO已用空间指示
wire rd_empty;       // 读时钟域下的FIFO空标志
wire rd_full;        // 读时钟域下的FIFO满标志
wire [7:0] rd_usedw; // 读时钟域下的FIFO已用空间指示

// 初始化块
initial
begin
    // 初始化时钟和复位信号
    wr_clk = 1'b1;
    rd_clk = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1;
end

// 生成写时钟信号
always #10 wr_clk = ~wr_clk;

// 生成读时钟信号
always #20 rd_clk = ~rd_clk;

// 计数器生成逻辑
always @(posedge wr_clk or negedge sys_rst_n)
    if (sys_rst_n == 1'b0)
        cnt <= 2'd0;
    else if (cnt == 2'd3)
        cnt <= 2'd0;
    else
        cnt <= cnt + 1'b1;

// 写请求信号生成逻辑
always @(posedge wr_clk or negedge sys_rst_n)
    if (sys_rst_n == 1'b0)
        wr_req <= 1'b0;
    else if (cnt == 2'd0 && rd_req == 1'b0)
        wr_req <= 1'b1;
    else
        wr_req <= 1'b0;

// 写入数据生成逻辑
always @(posedge wr_clk or negedge sys_rst_n)
    if (sys_rst_n == 1'b0)
        wr_data <= 8'd0;
    else if (wr_data == 8'd255 && wr_req == 1'b1)
        wr_data <= 8'd0;
    else if (wr_req == 1'b1)
        wr_data <= wr_data + 1'b1;

// FIFO写满状态检测逻辑       这段代码用于检测FIFO的写满状态，并使用两个寄存器wr_full_reg0和wr_full_reg1来同步FIFO的满状态信号wr_full。
always @(posedge wr_clk or negedge sys_rst_n)
    if (sys_rst_n == 1'b0)
    begin
        wr_full_reg0 <= 1'b0;
        wr_full_reg1 <= 1'b0;
    end
    else
    begin
        wr_full_reg0 <= wr_full;
        wr_full_reg1 <= wr_full_reg0;
    end

// 读请求信号生成逻辑    这段代码用于生成读请求信号rd_req，其目的是在FIFO满时启动读操作以防止FIFO溢出。
always @(posedge rd_clk or negedge sys_rst_n)
    if (sys_rst_n == 1'b0)
        rd_req <= 1'b0;
    else if (wr_full_reg1 == 1'b1)
        rd_req <= 1'b1;
    else if (rd_empty == 1'b1)
        rd_req <= 1'b0;

// 实例化被测试的FIFO模块
fifo_dcfifo fifo_dcfifo_inst
(
    .wr_clk(wr_clk),         // 连接写时钟信号
    .wr_req(wr_req),         // 连接写请求信号
    .wr_data(wr_data),       // 连接写入FIFO的数据
    .rd_clk(rd_clk),         // 连接读时钟信号
    .rd_req(rd_req),         // 连接读请求信号

    .rd_data(rd_data),       // 连接读取FIFO的数据
    .wr_empty(wr_empty),     // 连接写时钟域下的FIFO空标志
    .wr_full(wr_full),       // 连接写时钟域下的FIFO满标志
    .wr_usedw(wr_usedw),     // 连接写时钟域下的FIFO已用空间指示
    .rd_empty(rd_empty),     // 连接读时钟域下的FIFO空标志
    .rd_full(rd_full),       // 连接读时钟域下的FIFO满标志
    .rd_usedw(rd_usedw)      // 连接读时钟域下的FIFO已用空间指示
);

endmodule