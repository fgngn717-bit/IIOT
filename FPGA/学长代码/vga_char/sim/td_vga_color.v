`timescale     1ns/1ns
module   td_vga_color();

reg           sys_clk   ;//分频后的时钟信号
reg           sys_rst_n ;

wire           hsync     ;//输出行同步信号
wire           vsync     ;//输出列同步信号
wire   [15:0]  vga_rgb   ;//输出像素点信息

initial
    begin
    sys_clk  = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1 ;
    end

always  #10  sys_clk  = ~ sys_clk;

vga_color   vga_color_inst
(
.sys_clk      (sys_clk  ),
.sys_rst_n    (sys_rst_n),

.hsync        (hsync    ),
.vsync        (vsync    ),
.vga_rgb      (vga_rgb  )
);
endmodule