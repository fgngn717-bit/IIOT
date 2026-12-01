`timescale     1ns/1ns
module   td_vga_ctrl();

reg         sys_clk;
reg         sys_rst_n;
reg  [15:0] pix_data;

wire           vga_clk   ;
wire           locked    ;
wire           rst_n     ;

wire   [9:0]   pix_x     ;
wire   [9:0]   pix_y     ;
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

always  #10 sys_clk = ~sys_clk;

assign  rst_n = (sys_rst_n && locked);

always@(posedge  sys_clk or negedge sys_rst_n)
    if (sys_rst_n == 1'b0)
    pix_data <= 16'h0000;
    else if(pix_x >= 10'd0 && pix_x <= 10'd639 && pix_y >= 10'd0 && pix_y <=10'd479)
    pix_data <= 16'hffff;
    else
    pix_data <= 16'h0000;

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
.vsyns            (vsync     )   ,//输出列同步信号
.vga_rgb          (vga_rgb   )    //输出像素点信息
);

vga_pic   vga_pic_inst
(
.vga_clk          (vga_clk   )   ,//分频后的时钟信号
.sys_rst_n        (rst_n )   ,
.pix_x            (pix_x     )   ,//x
.pix_y            (pix_y     )   ,//y

.pix_data         (pix_data  )   ,//输入像素点色彩信息
);


endmodule