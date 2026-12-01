`timescale  1ns/1ns
module td_blocking();
    reg    sys_clk;
    reg    sys_rst_n;
    reg    [1:0]    in;//[1:0]为四位

    wire    [1:0]   out;

initial//赋值
    begin
    sys_clk = 1'b1;
    sys_rst_n <=1'b0;
    in <= 2'b0;
    #20
    sys_rst_n <= 1'b1; 
    end

always #10 sys_clk=~sys_clk;
always #20 in <={$random} % 4;//因为in为2'b0有四位所及除以4

blocking    blocking_inst//引用函数
(
    .sys_clk  (sys_clk),
    .sys_rst_n  (sys_rst_n),
    .in   (in),

   .out   (out)
);

endmodule