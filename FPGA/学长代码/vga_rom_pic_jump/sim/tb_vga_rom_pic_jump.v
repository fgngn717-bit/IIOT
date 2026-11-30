`timescale     1ns/1ns
module   tb_vga_rom_pic_jump();

reg    sys_clk   ;
reg    sys_rst_n ;

wire           hsync     ;
wire           vsync     ;
wire   [15:0]  vga_rgb   ;

initial
    begin
    sys_clk  = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1 ;
    end

always  #10  sys_clk  = ~sys_clk;

vga_rom_pic_jump   vga_rom_pic_jump_inst
(
    .sys_clk     (sys_clk  ),//分频后的时钟信号
    .sys_rst_n   (sys_rst_n),

    .hsync       (hsync    ),//输出行同步信号
    .vsync       (vsync    ),//输出列同步信号
    .vga_rgb     (vga_rgb  ) //输出像素点信息
);  

endmodule