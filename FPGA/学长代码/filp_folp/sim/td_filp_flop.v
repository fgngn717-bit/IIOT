`timescale  1ns/1ns
module td_filp_flop();

    reg    sys_clk;
    reg    sys_rst_n;
    reg    key_in;

    wire   led_out;

initial
    begin
    sys_clk  =1'b1;
    sys_rst_n <=1'b0;
    key_in <= 1'b0;
    #20  
    sys_rst_n <= 1'b1;
    #210
    sys_rst_n <=1'b0;
    #40
    sys_rst_n <= 1'b1;
    end

always #10  sys_clk = ~sys_clk;
always #20  key_in  <= {$random} % 2;

initial
    begin
    $timeformat(-9,0,"ns",6);
    $monitor("@time %t: key_in= %b, led_out = %b",$time, $key_in, $led_out);
    end

filp_flop   filp_flop_inst
(
    .sys_clk       (sys_clk),//输入时钟 即FPGA版中的晶振频率
    .sys_rst_n     (sys_rst_n),//复位信号分为同步复位与异步复位
    .key_in        (key_in),

    .led_out       (led_out)

);
endmodule