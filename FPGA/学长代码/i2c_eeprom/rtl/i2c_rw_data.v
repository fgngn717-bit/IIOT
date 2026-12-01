module i2c_rw_data
(
    input     wire         sys_clk    ,
    input     wire         sys_rst_n  ,
    input     wire         write      ,
    input     wire         read       ,
    input     wire  [7:0]  rd_data    ,
    input     wire         i2c_end    ,
    input     wire         i2c_clk    ,
    
    output    reg          i2c_start  ,
    output    reg          wr_en      ,
    output    reg   [15:0] byte_addr  ,  
    output    reg   [7:0]  wr_data    ,
    output    reg          rd_en      ,
    output    wire  [7:0]  fifo_data         
);

parameter      cnt_wr_rd_max  = 8'd200;
parameter      cnt_start_max  = 16'd5000;
parameter      cnt_data_max   = 8'd10;
parameter      cnt_wait_max   = 16'd1000;

wire   [7:0]   data_num       ;

reg            wr_valid       ;
reg    [7:0]   cnt_wr         ;
reg            rd_valid       ; 
reg    [7:0]   cnt_rd         ;
reg    [15:0]  cnt_start      ; 
reg    [7:0]   cnt_rd_num     ;
reg    [7:0]   cnt_wr_num     ;      
reg            fifo_rd_valid  ; 
reg            fifo_rd_en     ;
reg    [19:0]  cnt_wait       ;
reg    [7:0]   cnt_rd_fifo_num;

always@(posedge sys_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	wr_valid <= 1'b0;
	else    if(cnt_wr == cnt_wr_rd_max - 1)
	wr_valid <= 1'b0;
	else    if(write == 1'b1)
	wr_valid <= 1'b1;

always@(posedge sys_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_wr <= 8'd0;
	else    if(wr_valid == 1'b0)
	cnt_wr <= 8'd0;
	else    if(wr_valid == 1'b1)
	cnt_wr <= cnt_wr + 1'b1;

always@(posedge sys_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	rd_valid <= 1'b0;
	else    if(cnt_rd == cnt_wr_rd_max - 1)
	rd_valid <= 1'b0;
	else    if(read == 1'b1)
	rd_valid <= 1'b1;

always@(posedge sys_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_rd <= 8'd0;
	else    if(rd_valid == 1'b0)
	cnt_rd <= 8'd0;
	else    if(rd_valid == 1'b1)
	cnt_rd <= cnt_rd + 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_start <= 16'd0;
	else   if((wr_en == 1'b0) && (rd_en == 1'b0))
	cnt_start <= 16'd0;
	else   if(cnt_start == cnt_start_max - 1)
	cnt_start <= 16'd0;
	else   if((wr_en == 1'b1) || (rd_en == 1'b1))
	cnt_start <= cnt_start + 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_wr_num <= 8'd0;
	else    if(wr_en == 1'b0)
	cnt_wr_num <= 8'd0;
	else    if((wr_en == 1'b1) && (i2c_end == 1'b1))
	cnt_wr_num <= cnt_wr_num + 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_rd_num <= 8'd0;
	else    if(rd_en == 1'b0)
	cnt_rd_num <= 8'd0;
	else    if((rd_en == 1'b1) && (i2c_end == 1'b1))
	cnt_rd_num <= cnt_rd_num + 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	fifo_rd_valid <= 1'b0;
	else    if((cnt_rd_fifo_num == cnt_data_max) && (cnt_wait == cnt_wait_max - 1'b1))
	fifo_rd_valid <= 1'b0;
	else    if(data_num == cnt_data_max)
	fifo_rd_valid <= 1'b1;
	
always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)	
	fifo_rd_en <= 1'b0;
	else    if((cnt_rd_fifo_num < cnt_data_max) && (cnt_wait == cnt_wait_max - 1'b1))
	fifo_rd_en <= 1'b1;
	else
	fifo_rd_en <= 1'b0;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_wait <= 20'd0;
	else    if(fifo_rd_valid == 1'b0)
	cnt_wait <= 20'd0;
	else    if(cnt_wait == cnt_wait_max - 1'b1)
	cnt_wait <= 20'd0;
	else    if(fifo_rd_valid == 1'b1)
	cnt_wait <= cnt_wait + 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	cnt_rd_fifo_num <= 8'd0;
	else    if(fifo_rd_valid == 1'b0)
	cnt_rd_fifo_num <= 8'd0;
	else    if(fifo_rd_en == 1'b1)
	cnt_rd_fifo_num <= cnt_rd_fifo_num + 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	wr_en <= 1'b0;
	else     if((cnt_wr_num == cnt_data_max - 1'b1) && (i2c_end == 1'b1) && (wr_en == 1'b1))
	wr_en <= 1'b0;
	else     if(wr_valid == 1'b1)
	wr_en <= 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	rd_en <= 1'b0;
	else     if((cnt_rd_num == cnt_data_max - 1'b1) && (i2c_end == 1'b1) && (rd_en == 1'b1))
	rd_en <= 1'b0;
	else     if(rd_valid == 1'b1)
	rd_en <= 1'b1;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	i2c_start <= 1'b0;
	else    if(cnt_start == cnt_start_max - 1'b1)
	i2c_start <= 1'b1;
	else
	i2c_start <= 1'b0;

always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	byte_addr <= 16'h00_22;
	else    if((wr_en == 1'b0) && (rd_en == 1'b0))
	byte_addr <= 16'h00_22;
	else    if(((wr_en == 1'b1) || (rd_en == 1'b1)) && (i2c_end == 1'b1))
	byte_addr <= byte_addr + 1'b1;
	
always@(posedge i2c_clk or negedge sys_rst_n)
	if(sys_rst_n == 1'b0)
	wr_data <= 8'h01;
	else    if(wr_en == 1'b0)
	wr_data <= 8'h01;
	else    if((wr_en == 1'b1) && (i2c_end == 1'b1))
	wr_data <= wr_data + 1'b1;
	
fifo_read	fifo_read_inst 
(
.clock ( i2c_clk ),
.data  ( rd_data ),
.rdreq ( fifo_rd_en ),
.wrreq ( i2_end && rd_en ),
.q     ( fifo_data ),
.usedw ( data_num )
);
	

endmodule