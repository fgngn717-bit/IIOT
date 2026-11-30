module  vga
(
    input     wire            sys_clk    ,
    input     wire            vga_clk    ,	
    input     wire            sys_rst_n  ,
    input     wire            pi_flag    ,
    input     wire    [7:0]   pi_data    ,
	
    output    wire    [7:0]   rgb	     ,
    output    wire            hsync      ,
    output    wire    		  vsync
);

wire  [9:0]   pix_x      ;
wire  [9:0]   pix_y      ;
wire  [7:0]   pix_data   ;

uart_rx   uart_rx_inst
(
   .sys_clk     (sys_clk),
   .sys_rst_n   (rst_n),
   .rx          (rx),

   .po_data     (po_data),
   .po_flag     (po_flag)
);


vga_ctrl   vga_ctrl_inst
(
    .vga_clk       (vga_clk  ),//分频后的时钟信号
    .sys_rst_n     (sys_rst_n),
    .pix_data      (pix_data ),//输入像素点色彩信息

    .pix_x         (pix_x),//x
    .pix_y         (pix_y),//y
    .hsync         (hsync),//输出行同步信号
    .vsync         (vsync),//输出列同步信号
    .vga_rgb       (rgb) //输出像素点信息
);

vga_pic  vga_pic_inst
(
    .sys_clk       (sys_clk),
    .vga_clk       (vga_clk),
    .sys_rst_n     (sys_rst_n),
	.pi_data       (pi_data),
	.pi_flag       (pi_flag),	
    .pix_x         (pix_x   ), 
    .pix_y         (pix_y   ),

    .pix_data      (pix_data)
);
















endmodule