module ram
(
    input    wire    sys_clk  ,   // 系统时钟输入
    input    wire    sys_rst_n,   // 系统复位信号（低电平有效）
    input    wire    wr_key     ,  // 写按键输入
    input    wire    rd_key     ,  // 读按键输入

    output    wire    ds  ,       
    output    wire    oe  ,       
    output    wire    stcp,       
    output    wire    shcp        
);

// 内部连线声明
wire     wr_flag;    // 消抖后的写按键标志
wire     rd_flag;    // 消抖后的读按键标志
wire     wr_en  ;    // RAM写使能信号
wire  [7:0] addr;    // RAM地址总线（8位，寻址256字节）
wire  [7:0] wr_data; // 写入RAM的数据
wire     rd_en;     // RAM读使能信号
wire  [7:0] rd_data; // 从RAM读取的数据（实际未使用，因为直接连接到显示模块）
wire  [7:0] out_data;// RAM输出数据（连接到显示模块）

// 按键消抖模块实例化（写按键）
key_filter     key_filter_wr_inst
(
     .sys_clk     (sys_clk),    // 输入时钟
     .sys_rst_n   (sys_rst_n),  // 复位信号
     .key_in      (wr_key),     // 原始按键输入
     .key_flag    (wr_flag)     // 消抖后的按键标志输出
);

// 按键消抖模块实例化（读按键）
key_filter     key_filter_rd_inst
(
     .sys_clk     (sys_clk),    // 输入时钟
     .sys_rst_n   (sys_rst_n),  // 复位信号
     .key_in      (rd_key),     // 原始按键输入
     .key_flag    (rd_flag)     // 消抖后的按键标志输出
);

// RAM控制器模块实例化
ram_ctrl    ram_ctrl_inst
(
    .sys_clk      (sys_clk  ),  // 系统时钟
    .sys_rst_n    (sys_rst_n),  // 系统复位
    .wr_flag      (wr_flag  ),  // 消抖后的写按键信号
    .rd_flag      (rd_flag  ),  // 消抖后的读按键信号
                   
    .wr_en        (wr_en    ),  // RAM写使能输出
    .addr         (addr     ),  // RAM地址总线
    .wr_data      (wr_data  ),  // 写入RAM的数据
    .rd_en        (rd_en    )   // RAM读使能输出
);

// 256x8 RAM存储器实例化
ram256x8     ram256x8_inst 
(
    .aclr ( ~sys_rst_n ),       // 异步清除（低电平有效）
    .address ( addr ),          // 地址总线输入
    .clock ( sys_clk ),         // 时钟输入
    .data ( wr_data ),          // 数据输入
    .rden ( rd_en ),            // 读使能
    .wren ( wr_en ),            // 写使能
    .q ( out_data )             // 数据输出
);

// 74HC595动态显示模块实例化
seg_595_dynamic      seg_595_dynamic_inst
(
    .sys_clk      (sys_clk  ),  // 系统时钟
    .sys_rst_n    (sys_rst_n),  // 系统复位
    .data         ({12'b0,out_data}), // 16位显示数据（高12位补零，低8位为RAM数据）
    .point        (6'b000_000),  // 小数点控制（全关）
    .seg_en       (1'b0),       // 段选使能（固定开启）
    .sign         (1'b1),       // 符号位控制（固定正数）

    .ds           (ds  ),       // 串行数据输出
    .oe           (oe  ),       // 输出使能
    .stcp         (stcp),       // 存储寄存器时钟
    .shcp         (shcp)        // 移位寄存器时钟
);

endmodule