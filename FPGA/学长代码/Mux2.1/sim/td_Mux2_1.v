module  tb_Mux2_1;//模块的开始

reg     in_1;
reg     in_2;
reg     sel ;
wire    out ;//输出信号命名
td_Mux2_1  M1(in_1,in_2,sel,out);
initial    //给三个变量赋初值
    begin
        in_1    <=  1'b0;
        in_2    <=  1'b0;
        sel     <=  1'b0;
    end

always #10 in_1 <=  {$random} % 2;//always #10延时单位10ns 随机数(random)赋值   % 2只会出0或1 
always #10 in_2 <=  {$random} % 2;
always #10 sel <=  {$random} % 2;

initial    //显示函数
    begin
      $timeformat(-9,0,"ns",6);//显示时间格式-9表示1ns，0表示小数点后打印位数，6表示最小数字字符为6个
      $monitor("@time %t:in_1=%b in_2=%b sel=%b out=%b",$time,in_1,in_2,sel,out);
    end

Mux2_1  Mux2_1_inst    //实例化，即函数的调用
(
    .in_1(in_1),            //输入信号1   .表示选择
    .in_2(in_2),            //输入信号2
    .sel (sel),            //选通信号
    
    .out (out)             //输出信号
); 

endmodule

