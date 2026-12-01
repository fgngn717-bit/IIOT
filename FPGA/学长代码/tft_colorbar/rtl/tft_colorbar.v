module  tft_colorbar
(
	input    wire            sys_clk     ,
	input    wire            sys_rst_n   ,
	
    output   wire    [15:0]  tft_rgb     ,   //TFT显示数据
    output   wire            hsync       ,   //TFT行同步信号
    output   wire            vsync       ,   //TFT场同步信号
    output   wire            tft_clk     ,   //TFT像素时钟
    output   wire            tft_de      ,   //TFT数据使能
    output   wire            tft_bl          //TFT背光信号
);

wire         clk_9m   ;
wire         locked   ;
wire         rst_n    ;

wire  [9:0]   pix_x   ;
wire  [9:0]   pix_y   ;
wire  [15:0]  pix_data ;

assign    rst_n  =  (sys_rst_n && locked);

clk_gen     clk_gen_inst 
(
     .areset ( ~sys_rst_n ),
     .inclk0 ( sys_clk ),
     .c0     ( clk_9m ),
     .locked ( locked )
);

tft_ctrl    tft_ctrl_inst
(
    .clk_9m      (clk_9m   ),   //输入时钟,频率9MHz
    .sys_rst_n   (sys_rst_n),  
    .pix_data    (pix_data),   //待显示数据
    
    .pix_x       (pix_x  ),   
    .pix_y       (pix_y  ),  
    .tft_rgb     (tft_rgb),   //TFT显示数据
    .hsync       (hsync  ),   //TFT行同步信号
    .vsync       (vsync  ),   //TFT场同步信号
    .tft_clk     (tft_clk),   //TFT像素时钟
    .tft_de      (tft_de ),   //TFT数据使能
    .tft_bl      (tft_bl )    //TFT背光信号
);

tft_pic    tft_pic_inst
(
    .clk_9m      (clk_9m   ),   //输入工作时钟,频率9MHz
    .sys_rst_n   (sys_rst_n),  
    .pix_x       (pix_x    ),   
    .pix_y       (pix_y    ),   
                  
    .pix_data    (pix_data )    
);


endmodule