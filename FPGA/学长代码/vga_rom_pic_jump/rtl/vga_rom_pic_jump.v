module vga_rom_pic_jump
(
    input    wire           sys_clk   ,//分频后的时钟信号
    input    wire           sys_rst_n ,

    output   wire           hsync     ,//输出行同步信号
    output   wire           vsync     ,//输出列同步信号
    output   wire   [15:0]  vga_rgb    //输出像素点信息
);  

wire           vga_clk   ;
wire           locked    ;
wire           rst_n     ;
wire   [9:0]   pix_x     ;
wire   [9:0]   pix_y     ;
wire   [15:0]  pix_data   ;

assign    rst_n = (sys_rst_n  &&  locked);

clk_gen     clk_gen_inst 
(
     .areset ( ~sys_rst_n ),
     .inclk0 ( sys_clk ),
     .c0     ( vga_clk ),
     .locked ( locked )
     );

vga_ctrl   vga_ctrl_inst
(
.vga_clk          (vga_clk   )   ,//分频后的时钟信号
.sys_rst_n        (rst_n )   ,
.pix_data         (pix_data  )   ,//输入像素点色彩信息

.pix_x            (pix_x     )   ,//x
.pix_y            (pix_y     )   ,//y
.hsync            (hsync     )   ,//输出行同步信号
.vsync            (vsync     )   ,//输出列同步信号
.vga_rgb          (vga_rgb   )    //输出像素点信息
);

vga_pic   vga_pic_inst
(
.vga_clk          (vga_clk   )   ,//分频后的时钟信号
.sys_rst_n        (rst_n )   ,
.pix_x            (pix_x     )   ,//x
.pix_y            (pix_y     )   ,//y

.pix_data         (pix_data  )  //输入像素点色彩信息
);



endmodule