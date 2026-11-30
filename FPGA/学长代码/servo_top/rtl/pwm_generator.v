module pwm_generator 
(
    input     wire        clk     ,          // 系统时钟 50MHz
    input     wire        rst_n   ,        // 复位信号，低电平有效
    input     wire [15:0] duty    ,  // 占空比控制值 0-20000 (对应0.5ms-2.5ms)
    output    reg         pwm_out       // PWM输出信号
);

// 20ms周期 = 1,000,000个时钟周期 @50MHz (50MHz * 0.02s = 1,000,000)
parameter PERIOD = 1_000_000;  // 20ms周期
// 0.5ms对应高电平 = 25,000个周期 @50MHz
// 2.5ms对应高电平 = 125,000个周期 @50MHz
// duty范围：25000 ~ 125000，对应0~180度

reg [19:0] counter;  // 20位计数器

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        counter <= 20'd0;
        pwm_out <= 1'b0;
    end else begin
        if (counter >= PERIOD) begin
            counter <= 20'd0;
        end else begin
            counter <= counter + 1'b1;
        end
        
        // 产生PWM波形
        if (counter < duty) begin
            pwm_out <= 1'b1;
        end else begin
            pwm_out <= 1'b0;
        end
    end
end

endmodule