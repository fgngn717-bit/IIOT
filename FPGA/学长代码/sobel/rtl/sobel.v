module sobel
(
	input    wire          sys_clk  ,
	input    wire          sys_rst_n,
	input    wire          rx       ,

    output   wire          tx       ,
    output   wire          hsync    ,
    output   wire          vsync    ,
    output   wire  [7:0]   rgb       
);

wire          vga_clk    ;
wire          clk_50M    ;
wire          locked     ;
wire   [7:0]  rx_data    ;
wire          rx_flag    ;
wire   [7:0]  po_data    ;
wire          po_flag    ;

assign    rst_n = (sys_rst_n & locked);

clk_gen	clk_gen_inst 
(
	.areset ( ~sys_rst_n ),
	.inclk0 ( sys_clk ),
	.c0     ( vga_clk ),
	.c1     ( clk_50M ),
	.locked ( locked )
);


uart_rx  uart_rx_inst
(
    .sys_clk     (clk_50M),
    .sys_rst_n   (rst_n),
    .rx          (rx),

    .po_data     (rx_data),
    .po_flag     (rx_flag)
);

uart_tx   uart_tx_inst
(
    .sys_clk     (clk_50M),
    .sys_rst_n   (rst_n),
    .pi_data     (po_data),
    .pi_flag     (po_flag),

    .tx          (tx)
);

sobel_ctrl  sobel_ctrl_inst
(
	.sys_clk    (clk_50M),
	.sys_rst_n  (rst_n),
	.pi_flag    (rx_flag),
	.pi_data    (rx_data),

	.po_flag    (po_flag),
	.po_data    (po_data)
);

vga     vga_inst
(
    .sys_clk    (clk_50M),
    .vga_clk    (vga_clk),	
    .sys_rst_n  (rst_n),
    .pi_flag    (po_flag),
    .pi_data    (po_data),

    .rgb	    (rgb   ) ,
    .hsync      (hsync ),
    .vsync      (vsync )
);

endmodule