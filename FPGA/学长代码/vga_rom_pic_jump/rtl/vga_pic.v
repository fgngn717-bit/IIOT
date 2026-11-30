module vga_pic
(
    input    wire             vga_clk   ,
    input    wire             sys_rst_n ,
    input    wire    [9:0]    pix_x     , 
    input    wire    [9:0]    pix_y     ,

    output   wire    [15:0]   pix_data
);
parameter    H_VALLD = 10'd60,
             V_VALLD = 10'd50;

parameter    H_PIC = 10'd10,
			 V_PIC = 10'd10,
			 PIC_SIZE = 14'd100;

parameter    RED     =  16'hF800,      
             ORANGE  =  16'hFC00, 
             YELLOW  =  16'hFFE0, 
             GREEN   =  16'h07E0, 
             CYAN    =  16'h07FF, 
             OLUE    =  16'h001F, 
             PURPPLE =  16'hF81F, 
             BLACK   =  16'h0000, 
             WHITE   =  16'hFFFF, 
             GRAY    =  16'hD69A;

wire            rd_en     ;
wire  [15:0]    pic_data  ;

reg   [15:0]    data_pix  ;
reg             pic_vaild ; 
reg   [13:0]    rom_addr  ;
reg   [9:0]     x_move    ;
reg   [9:0]     y_move    ;
reg             x_flag    ;
reg             y_flag    ;


assign  pix_data = (pic_vaild == 1'b1) ? pic_data : data_pix;

assign  rd_en = ((pix_x >= (x_move))
				&&(pix_x < (x_move + H_PIC))
				&&(pix_y <= (y_move))
				&&(pix_y < (y_move + V_PIC)));

always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
	x_flag  <=  1'b0;
	else     if(x_move == 10'd0)
	x_flag  <=  1'b0;
	else     if((x_move == H_VALLD - H_PIC - 2'd2) && (pix_x == H_VALLD - 1'b1) && (pix_y == V_VALLD - 1'b1))     //延迟两个时钟信号：因为本系统中实际显示延迟一拍
	x_flag  <=  1'b1;

always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
	x_move <= 10'd0;
	else    if((x_flag == 1'b0)&& (pix_x == H_VALLD - 1'b1) && (pix_y == V_VALLD - 1'b1))
	x_move <= x_move + 1'b1;
	else    if((x_flag == 1'b1)&& (pix_x == H_VALLD - 1'b1) && (pix_y == V_VALLD - 1'b1))
	x_move <= x_move - 1'b1;

always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
	y_flag  <=  1'b0;
	else     if(y_move == 10'd0)
	y_flag  <=  1'b0;
	else     if((y_move == V_VALLD - V_PIC - 1'b1) && (pix_x == V_VALLD - 1'b1) && (pix_y == V_VALLD - 1'b1))
	y_flag  <=  1'b1;
	
always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
	y_move <= 10'd0;
	else    if((y_flag == 1'b0)&& (pix_x == H_VALLD - 1'b1) && (pix_y == V_VALLD - 1'b1))
	y_move <= y_move + 1'b1;
	else    if((y_flag == 1'b1)&& (pix_x == H_VALLD - 1'b1) && (pix_y == V_VALLD - 1'b1))
	y_move <= y_move - 1'b1;

always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
	pic_vaild <= 1'b0;
	else
	pic_vaild <= rd_en;
	
always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
	rom_addr <= 14'd0;
	else    if(rom_addr == PIC_SIZE - 1'b1)
	rom_addr <= 14'd0;
	else    if(rd_en == 1'b1)
	rom_addr <= rom_addr + 1'b1;

always@(posedge  vga_clk  or   negedge  sys_rst_n)
    if(sys_rst_n  == 1'b0)
      data_pix  <= 16'd0;
      else    if((pix_x  >= 0  &&  pix_x < (H_VALLD/10) * 1))
      data_pix     <= RED;
      else  if((pix_x  >=((H_VALLD/10) * 1)  &&  pix_x < (H_VALLD/10) * 2))
      data_pix     <= ORANGE;
      else  if((pix_x  >=((H_VALLD/10) * 2)  &&  pix_x < (H_VALLD/10) * 3))
      data_pix     <= YELLOW;
      else  if((pix_x  >=((H_VALLD/10) * 3)  &&  pix_x < (H_VALLD/10) * 4))
      data_pix     <= GREEN;
      else  if((pix_x  >=((H_VALLD/10) * 4)  &&  pix_x < (H_VALLD/10) * 5))
      data_pix     <= CYAN;
      else  if((pix_x  >=((H_VALLD/10) * 5)  &&  pix_x < (H_VALLD/10) * 6))
      data_pix     <= OLUE;
      else  if((pix_x  >=((H_VALLD/10) * 6)  &&  pix_x < (H_VALLD/10) * 7))
      data_pix     <= PURPPLE;
      else  if((pix_x  >=((H_VALLD/10) * 7)  &&  pix_x < (H_VALLD/10) * 8))
      data_pix     <= BLACK;
      else  if((pix_x  >=((H_VALLD/10) * 8)  &&  pix_x < (H_VALLD/10) * 9))
      data_pix     <= WHITE;
      else  if((pix_x  >=((H_VALLD/10) * 9)  &&  pix_x < H_VALLD))
      data_pix     <= GRAY;
    else
      data_pix     <= BLACK;

rom_pic	rom_pic_inst 
(
	.address(rom_addr),
	.clock  (vga_clk  ),
	.rden   (rd_en),
	.q      (pic_data)
);

endmodule