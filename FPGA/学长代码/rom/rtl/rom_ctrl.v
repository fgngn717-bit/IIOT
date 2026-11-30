module rom_ctrl
(
    input    wire    sys_clk,
    input    wire    sys_rst_n,
    input    wire    key1,
    input    wire    key2,

    output    reg    [7:0]   addr

);
parameter    cnt_max  = 24'd99;

reg    key1_en;
reg    key2_en;
reg    [23:0]   cnt;

always@(posedge sys_clk or negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    cnt  <= 24'd0;
    else  if(cnt == cnt_max || key1_en == 1'b1 || key2_en == 1'b1 )
    cnt  <= 24'd0;
    else
    cnt <=  cnt  + 1'b1;

always@(posedge sys_clk or negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    key1_en  <=  1'b0;
    else  if(key2== 1'b1)
    key1_en  <=  1'b0;
    else  if(key1== 1'b1)
    key1_en  <=  ~key1_en;
    else
    key1_en  <= key1_en;
    
always@(posedge sys_clk or negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    key2_en  <=  1'b0;
    else  if(key1== 1'b1) 
    key2_en  <=  1'b0;
    else  if(key2== 1'b1)
    key2_en  <=  ~key2_en;
    else
    key2_en  <= key2_en;

always@(posedge sys_clk or negedge  sys_rst_n)
    if(sys_rst_n == 1'b0)
    addr  <=  8'd0;
    else  if(addr == 8'd255 && cnt ==cnt_max)
    addr  <=  8'd0;
    else  if(key1_en == 1'b1)
    addr <= 8'd89;
    else  if(key2_en == 1'b1)
    addr <= 8'd199;
    else
    addr  <=  addr + 1'b1;

endmodule