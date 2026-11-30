`timescale   1ns/1ns
module   td_seg_static();
    reg    sys_clk;
    reg    sys_rst_n;

    wire    [5:0]   sel;
    wire    [7:0]   seg;
initial
    begin
    sys_clk = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1;
    end

always  #10  sys_clk = ~sys_clk;

seg_static     seg_static_inst
(
     .sys_clk       (sys_clk),
     .sys_rst_n     (sys_rst_n),

     .sel           (sel),//定义位置在哪里
     .seg           (seg)//定义数码管显示的数字
);

endmodule



