module servo_controller 
(
    input    wire                 clk      ,              // 50MHz时钟
    input    wire                 rst_n    ,            // 复位
    input    wire     [5:0]       angle_en ,   // 舵机使能信号，每位对应一个舵机
    input    wire     [15:0]      angle_1  ,   // 舵机1角度值 0-180
    input    wire     [15:0]      angle_2  ,   // 舵机2角度值 0-180
    input    wire     [15:0]      angle_3  ,   // 舵机3角度值 0-180
    input    wire     [15:0]      angle_4  ,   // 舵机4角度值 0-180
    input    wire     [15:0]      angle_5  ,   // 舵机5角度值 0-270（特殊处理）
    input    wire     [15:0]      angle_6  ,   // 舵机6角度值 0-180
    output   wire                 pwm_out_1,       // 舵机1 PWM信号
    output   wire                 pwm_out_2,       // 舵机2 PWM信号
    output   wire                 pwm_out_3,       // 舵机3 PWM信号
    output   wire                 pwm_out_4,       // 舵机4 PWM信号
    output   wire                 pwm_out_5,       // 舵机5 PWM信号
    output   wire                 pwm_out_6        // 舵机6 PWM信号
);

// 角度转占空比：angle:0-180 -> duty:25000-125000
// duty = 25000 + angle * (100000/180) = 25000 + angle * 556
function [15:0] angle_to_duty;
    input [15:0] angle;
    input [15:0] max_angle;
    begin
        // 默认范围0-180度，对应占空比25000-125000
        if (angle > max_angle)
            angle_to_duty = 25000 + max_angle * 556;
        else
            angle_to_duty = 25000 + angle * 556;
    end
endfunction

// 舵机5专用角度转占空比：0-270度
function [15:0] angle_to_duty_servo5;
    input [15:0] angle;
    begin
        if (angle > 270)
            angle_to_duty_servo5 = 25000 + 270 * 370;
        else
            angle_to_duty_servo5 = 25000 + angle * 370;  // 100000/270 ≈ 370
    end
endfunction

wire [15:0] duty_1, duty_2, duty_3, duty_4, duty_5, duty_6;

assign duty_1 = angle_en[0] ? angle_to_duty(angle_1, 16'd180) : 16'd0;
assign duty_2 = angle_en[1] ? angle_to_duty(angle_2, 16'd180) : 16'd0;
assign duty_3 = angle_en[2] ? angle_to_duty(angle_3, 16'd180) : 16'd0;
assign duty_4 = angle_en[3] ? angle_to_duty(angle_4, 16'd180) : 16'd0;
assign duty_5 = angle_en[4] ? angle_to_duty_servo5(angle_5) : 16'd0;
assign duty_6 = angle_en[5] ? angle_to_duty(angle_6, 16'd180) : 16'd0;

// 实例化6个PWM生成器
pwm_generator   pwm_generator_inst1
(
    .clk(clk), 
	.rst_n(rst_n),
	.duty(duty_1), 
	.pwm_out(pwm_out_1)
);

pwm_generator   pwm_generator_inst2
(
    .clk(clk), 
	.rst_n(rst_n),
	.duty(duty_2), 
	.pwm_out(pwm_out_2)
);

pwm_generator   pwm_generator_inst3
(
    .clk(clk), 
	.rst_n(rst_n),
	.duty(duty_3), 
	.pwm_out(pwm_out_3)
);

pwm_generator   pwm_generator_inst4
(
    .clk(clk), 
	.rst_n(rst_n),
	.duty(duty_4), 
	.pwm_out(pwm_out_4)
);

pwm_generator   pwm_generator_inst5
(
    .clk(clk), 
	.rst_n(rst_n),
	.duty(duty_5), 
	.pwm_out(pwm_out_5)
);

pwm_generator   pwm_generator_inst6
(
    .clk(clk), 
	.rst_n(rst_n),
	.duty(duty_6), 
	.pwm_out(pwm_out_6)
);

endmodule