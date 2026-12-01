`timescale    1ns/1ns

module  tb_tft_colorbar();

reg           sys_clk   ;//分频后的时钟信号
reg           sys_rst_n ;

wire           hsync     ;//输出行同步信号
wire           vsync     ;//输出列同步信号
wire   [15:0]  tft_rgb   ;//输出像素点信息
wire           tft_clk   ;
wire           tft_de    ;
wire           tft_bl    ;


initial
    begin
    sys_clk  = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1 ;
    end

always  #10  sys_clk  = ~ sys_clk;

tft_colorbar     tft_colorbar_inst
(
	.sys_clk         (sys_clk  ),
	.sys_rst_n       (sys_rst_n),

    .tft_rgb         (tft_rgb  ),   //TFT显示数据
    .hsync           (hsync    ),   //TFT行同步信号
    .vsync           (vsync    ),   //TFT场同步信号
    .tft_clk         (tft_clk  ),   //TFT像素时钟
    .tft_de          (tft_de   ),   //TFT数据使能
    .tft_bl          (tft_bl   )    //TFT背光信号
);


endmodule