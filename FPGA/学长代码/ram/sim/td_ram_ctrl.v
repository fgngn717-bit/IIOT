`timescale   1ns/1ns
module  td_ram_ctrl();

reg    sys_clk     ; 
reg    sys_rst_n   ; 
reg    wr_flag     ; 
reg    rd_flag     ; 
                  
wire   wr_en       ;
wire   addr        ;
wire   wr_data     ;
wire   rd_en       ;
wire  [7:0]  data_out; 

initial
    begin
    sys_clk = 1'b1;
    sys_rst_n <= 1'b0;
    wr_flag  <= 1'b0;
    rd_flag  <= 1'b0;
    #20
    sys_rst_n  <= 1'b1;
    #1000
//读信号
    rd_flag  <=  1'b1;
    #20
    rd_flag  <=  1'b0;
    #6000
//写信号   一周期中有11个时钟周期   一组有256个数据 256X11 =2816
    wr_flag  <=  1'b1;
    #20
    wr_flag  <=  1'b0;
    #6000
//读信号
    rd_flag  <=  1'b1;
    #20
    rd_flag  <=  1'b0;
    #6000
//写信号   一周期中有11个时钟周期   一组有256个数据 256X11 =2816
    wr_flag  <=  1'b1;
    #20
    wr_flag  <=  1'b0;
    end

always #10  sys_clk = ~sys_clk;

defparam    ram_ctrl_inst.cnt_max = 10;

ram_ctrl    ram_ctrl_inst
(
    .sys_clk      (sys_clk  ),
    .sys_rst_n    (sys_rst_n),
    .wr_flag      (wr_flag  ),//写入信号，消抖后的信号
    .rd_flag      (rd_flag  ),//读入信号，消抖后的信号
                   
    .wr_en        (wr_en    ),//写入使能信号
    .addr         (addr     ),
    .wr_data      (wr_data  ),
    .rd_en        (rd_en    )  //读入使能信号
);

ram256x8     ram256x8_inst 
(
    .aclr ( ~sys_clk ),
    .address ( addr ),
    .clock ( sys_clk ),
    .data ( wr_data ),
    .rden ( rd_en ),
    .wren ( wr_en ),
    .q ( data_out )
);

endmodule