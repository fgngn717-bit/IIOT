`timescale   1ns/1ns
module  td_ram();

reg    sys_clk     ; 
reg    sys_rst_n   ; 
reg    wr_key     ; 
reg    rd_key     ; 

wire     ds       ;
wire     oe       ;
wire     stcp     ;
wire     shcp     ;

initial
    begin
    sys_clk = 1'b1;
    sys_rst_n <= 1'b0;
    wr_key  = 1'b1;
    rd_key  = 1'b1;
    #20
    sys_rst_n  <= 1'b1;
    #10000
//rd_key
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #200
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
//wr_key
    #200000
    wr_key = 1'b0;
    #20
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #20
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #200
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #20
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #20
    wr_key = 1'b1; 
    #10000
//rd_key
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #200
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #20
    rd_key = 1'b0;
    #20
    rd_key = 1'b1;
    #200000
//wr_key
    wr_key = 1'b0;
    #20
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #20
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #200
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #20
    wr_key = 1'b1;
    #20
    wr_key = 1'b0;
    #20
    wr_key = 1'b1; 
    end

always #10  sys_clk = ~sys_clk;

defparam    ram_inst.ram_ctrl_inst.cnt_max = 10;

ram   ram_inst
(
    .sys_clk        (sys_clk  ),
    .sys_rst_n      (sys_rst_n),
    .wr_key         (wr_key   ),
    .rd_key         (rd_key   ),
	
    . ds            ( ds      ),
    . oe            ( oe      ),
    . stcp          ( stcp    ),
    . shcp          ( shcp    )
);



endmodule