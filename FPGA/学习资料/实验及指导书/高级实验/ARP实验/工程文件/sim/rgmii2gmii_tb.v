/**************************************************************
@File    :   rgmii2gmii_tb.v
@Time    :   2023/04/27 19:48:42
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   UTF-8 
@Function:    
**************************************************************/
`timescale 1ns/1ps
module rgmii2gmii_tb ();

parameter CLK_CYCLE = 20;
reg	sys_clk,sys_rst_n;

reg     [1:0]   key;

always #10 sys_clk = ~sys_clk;
initial begin
    sys_clk = 1'b0;
    sys_rst_n = 1'b0;
    key = 2'b00;
    #(CLK_CYCLE*2);
    sys_rst_n = 1'b1;

    force arp_test.phy_init_done = 1;

    #20000;
    key = 2'b10;
    #20;
    key = 2'b00;
end

wire    [3:0]    rgmii_txdata   ; 
wire             rgmii_txclk    ; 
wire             rgmii_txen     ; 

/**************************************************************
                            模拟PC发送ARP REQ
**************************************************************/
    wire            clk_125m        ;
    wire            clk_125m_s      ;

    wire    [7:0]   gmii_txdata     ;
    wire            gmii_txclk      ;
    wire            gmii_txen       ;
    wire            gmii_txerr      ; 

udp_pll	udp_pll_tb (
	.areset     ( ~sys_rst_n    ),
	.inclk0     ( sys_clk   ),
	.c0         ( clk_125m  ),  
	.c1         ( clk_125m_s ),  //45°移位
    .c2         ( debug_clk ),  //250m
	.locked     (  )
);

ethnernet_tx_top ethnernet_tx_top_inst (
    /*input           */.clk             (clk_125m  ),       //gmii工作时钟  125M
    /*input           */.rst_n           (sys_rst_n ),
    //用户接口
    /*input           */.tx_start        (  ),
    /*input   [7:0]   */.tx_data         (  ),
    /*input           */.tx_data_vld     (  ),
    /*input   [15:0]  */.tx_data_len     (  ),   //需要发送数据的长度，在rdy和start同时为高电平时锁存数据
    /*output          */.tx_rdy          ( ),   //1：上次的数据已经发送完成     0:还在发送上次的数据
    //arp
    /*input           */.arp_req         (key[0]   ),   //需要FPGA发送一次arp请求报文
    /*input           */.arp_ack         (key[1]   ),   //需要FPGA发送一次arp应答报文
    //udp_config
    /*input   [47:0]  */.dst_mac         (48'h12_34_56_78_9a_bc ),   //目的MAC      向FPGA发送数据
    /*input   [31:0]  */.dst_ip          (32'hC0_A8_01_64       ),   //目的IP
    /*input   [15:0]  */.dst_port        (32'h1770              ),   //目的端口
    /*input   [47:0]  */.src_mac         (48'hD4_93_90_17_C7_FA ),   //源端MAC
    /*input   [31:0]  */.src_ip          (32'hC0_A8_01_C8       ),   //源端IP
    /*input   [15:0]  */.src_port        (32'h1388              ),   //源端端口
    /*output  [7:0]   */.gmii_txdata     (gmii_txdata           ),
    /*output          */.gmii_txclk      (gmii_txclk            ),
    /*output          */.gmii_txen       (gmii_txen             ),
    /*output          */.gmii_txerr      (                      )
);

gmii2rgmii gmii2rgmii(
	/* input			 */.rst_n			(sys_rst_n      ),

    /* input            */.gmii_tx_clk      (gmii_txclk     ), //GMII 发送时钟
    /* input            */.gmii_tx_en       (gmii_txen      ), //GMII 发送数据使能信号
    /* input   [7:0]    */.gmii_txd         (gmii_txdata    ), //GMII 发送数据

    /* output           */.rgmii_txc        (rgmii_txclk    ), //RGMII 发送时钟 
    /* output reg	    */.rgmii_tx_ctl     (rgmii_txen     ), //RGMII 发送数据控制信号
    /* output  [3:0]    */.rgmii_txd        (rgmii_txdata   )  //RGMII 发送数据
);


/**************************************************************
                            FPGA
**************************************************************/


arp_test arp_test(
    /* input            */.clk          (sys_clk    ),       //晶振提供的50M时钟
    /* input            */.rst_n        (sys_rst_n  ),

    /* input   [1:0]    */.key          (        ),


    /* output  [3:0]    */.rgmii_txdata (),
    /* output           */.rgmii_txclk  (),
    /* output           */.rgmii_txen   (),

    /* input   [3:0]    */.rgmii_rxdata (rgmii_txdata),
    /* input            */.rgmii_rxclk  (rgmii_txclk),
    /* input            */.rgmii_rxen   (rgmii_txen)
);



endmodule
