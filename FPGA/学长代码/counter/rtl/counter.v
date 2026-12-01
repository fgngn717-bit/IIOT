module counter
#(
    parameter CNT_Max = 25'd24_999_999  // 参数化计数器最大值，默认24,999,999
)
(
    input wire sys_clk,     // 系统时钟输入
    input wire sys_rst_n,   // 异步低电平复位信号
    output reg led_out      // LED控制输出
);
 
// 内部寄存器定义
reg [24:0] cnt;    // 25位计数器，用于计数时钟周期
reg cnt_flag;      // 计数器标志信号，在计数器达到最大值前一个周期置高

// 这是一个异步复位、同步计数的计数器
always @(posedge sys_clk or negedge sys_rst_n) 
    if (sys_rst_n == 1'b0)       // 异步复位条件
        cnt <= 25'd0;            // 复位时计数器清零
    else if (cnt == CNT_Max)     // 计数器达到最大值条件
        cnt <= 25'd0;            // 计数器归零
    else                         // 正常计数条件
        cnt <= cnt + 25'd1;      // 计数器加1

 
// 计数器标志信号生成逻辑
// 产生一个单周期的脉冲信号，在计数器达到最大值前一个周期置高
always @(posedge sys_clk or negedge sys_rst_n) 
    if (sys_rst_n == 1'b0)       // 异步复位条件
        cnt_flag <= 1'b0;        // 复位时标志信号清零
    else if (cnt == CNT_Max - 25'd1)  // 计数器达到最大值前一个周期
        cnt_flag <= 1'b1;        // 标志信号置高
    else                         // 其他情况
        cnt_flag <= 1'b0;        // 标志信号清零 */

// LED输出控制逻辑
// 根据计数器状态翻转LED输出
always @(posedge sys_clk or negedge sys_rst_n) 
    if (sys_rst_n == 1'b0)       // 异步复位条件
        led_out <= 1'b0;         // 复位时LED输出低电平
    else if (cnt == CNT_Max)     // 计数器达到最大值条件
        led_out <= ~led_out;     // 翻转LED状态
    else                         // 其他情况
        led_out <= led_out;      // 保持LED当前状态
endmodule