`timescale 1ns/1ns  // 定义时间单位和精度，1ns为单位，1ns为精度
 
module td_counter();  // 测试平台模块定义，无端口
 
    // 测试平台内部信号定义
    reg sys_clk;      // 系统时钟信号
    reg sys_rst_n;    // 系统复位信号(低电平有效)
    wire led_out;     // 连接被测模块的LED输出
 
    // 初始块 - 用于初始化信号和设置复位
    initial begin
        sys_clk = 1'b1;       // 初始时钟设置为高电平
        sys_rst_n <= 1'b0;    // 初始复位信号为低电平(复位状态)
        #20                   // 等待20ns
        sys_rst_n <= 1'b1;    // 20ns后释放复位
    end
 
    // 时钟生成器 - 产生周期为20ns(50MHz)的时钟信号
    always #10 sys_clk = ~sys_clk;  // 每10ns翻转一次时钟，产生周期20ns的方波
 
    // 监视器 - 用于观察LED输出变化
    initial begin
        $timeformat(-9, 0, "ns", 6);  // 设置时间显示格式
        $monitor("@time %t: led_out= %b", $time, led_out);  // 监控led_out变化
    end
    
    // 实例化被测计数器模块
    counter  
    #(
        .CNT_Max(25'd24)  // 设置计数器最大值为24(覆盖默认值)
    )
    counter_inst  // 实例名称
    (
        .sys_clk(sys_clk),    // 连接系统时钟
        .sys_rst_n(sys_rst_n), // 连接系统复位
        .led_out(led_out)     // 连接LED输出
    );
 
endmodule