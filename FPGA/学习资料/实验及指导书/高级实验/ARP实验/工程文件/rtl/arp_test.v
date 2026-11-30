/**************************************************************
@File    :   arp_test.v
@Time    :   2023/04/27 17:23:01
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   UTF-8 
@Function:    
**************************************************************/
module arp_test(
    input           clk         ,       //晶振提供的50M时钟
    input           rst_n       ,
    input   [1:0]   key         ,
    output          debug_clk   ,
    output  [3:0]   rgmii_txdata,
    output          rgmii_txclk ,
    output          rgmii_txen  ,
    input   [3:0]   rgmii_rxdata,
    input           rgmii_rxclk ,
    input           rgmii_rxen  
);

    wire    [7:0]   gmii_txdata     ;
    wire            gmii_txclk      ;
    wire            gmii_txen       ;
    wire            gmii_txerr      ; 

    wire    [7:0]   gmii_rxdata     ;
    wire            gmii_rxclk      ;
    wire            gmii_rxen       ;
    wire            gmii_rxerr      ; 

    wire            clk_125m        ;
    wire            sys_rst_n       ;

    wire            tx_start        ;
    wire    [7:0]   tx_data         ;
    wire            tx_data_vld     ;
    wire    [15:0]  tx_data_len     ;
    wire            tx_rdy          ;

    wire            phy_init_done   ;
    wire            pll_lock        ;
    wire            clk_125m_s      ;
    wire    [1:0]   key_flag        ;
    wire    [47:0]  arp_mac         ;
    wire    [31:0]  arp_ip          ;
    (* keep *) wire            arp_req_vld;
    (* keep *) wire            arp_ack_vld;

    wire    [47:0]  dst_mac         ;
    wire    [31:0]  dst_ip          ;
    wire    [15:0]  dst_port        ;
    wire    [47:0]  src_mac         ;
    wire    [31:0]  src_ip          ;
    wire    [15:0]  src_port        ;

    assign  sys_rst_n = pll_lock;

udp_pll	udp_pll_inst (
	.areset     ( ~rst_n     ),
	.inclk0     ( clk        ),
	.c0         ( clk_125m   ),  
	.c1         ( clk_125m_s ),  //45°移位
    .c2         ( debug_clk  ),  //250m
	.locked     ( pll_lock   )
);


eth_addr_ctrl eth_addr_ctrl_inst(
    /* input            */.clk              (clk_125m   ),
    /* input            */.rst_n            (sys_rst_n  ),
    /* input            */.arp_ack          (arp_ack_vld),
    /* input   [47:0]   */.arp_mac          (arp_mac    ),   //更新的目的MAC地址
    /* output  [47:0]   */.dst_mac          (dst_mac    ),   //目的MAC
    /* output  [31:0]   */.dst_ip           (dst_ip     ),   //目的IP
    /* output  [15:0]   */.dst_port         (dst_port   ),   //目的端口
    /* output  [47:0]   */.src_mac          (src_mac    ),   //源端MAC
    /* output  [31:0]   */.src_ip           (src_ip     ),   //源端IP
    /* output  [15:0]   */.src_port         (src_port   )    //源端端口
);

ethnernet_tx_top ethnernet_tx_top_inst (
    /*input           */.clk             (clk_125m  ),       //gmii工作时钟  125M
    /*input           */.rst_n           (sys_rst_n ),
    //用户接口
    /*input           */.tx_start        (0),
    /*input   [7:0]   */.tx_data         (0),
    /*input           */.tx_data_vld     (0),
    /*input   [15:0]  */.tx_data_len     (0),   //需要发送数据的长度，在rdy和start同时为高电平时锁存数据
    /*output          */.tx_rdy          (tx_rdy        ),   //1：上次的数据已经发送完成     0:还在发送上次的数据
    //arp
    /*input           */.arp_req         (tx_rdy && key_flag[0] ),   //需要FPGA发送一次arp请求报文
    /*input           */.arp_ack         (tx_rdy && (arp_req_vld || key_flag[1]) ),   //需要FPGA发送一次arp应答报文
    //udp_config
    /*input   [47:0]  */.dst_mac         (dst_mac               ),   //目的MAC
    /*input   [31:0]  */.dst_ip          (dst_ip                ),   //目的IP
    /*input   [15:0]  */.dst_port        (dst_port              ),   //目的端口
    /*input   [47:0]  */.src_mac         (src_mac               ),   //源端MAC
    /*input   [31:0]  */.src_ip          (src_ip                ),   //源端IP
    /*input   [15:0]  */.src_port        (src_port              ),   //源端端口
    /*output  [7:0]   */.gmii_txdata     (gmii_txdata           ),
    /*output          */.gmii_txclk      (gmii_txclk            ),
    /*output          */.gmii_txen       (gmii_txen             ),
    /*output          */.gmii_txerr      (                      )
);

key #(.KEY_WIDTH(2)) key_inst(
    /*input                           */.sys_clk     (clk       ),
    /*input                           */.sys_rst_n   (sys_rst_n ),
    /*input       [KEY_WIDTH - 1:0]   */.key_in      (key       ),
    /*output  reg [KEY_WIDTH - 1:0]   */.key_flag    (key_flag  )
);

gmii2rgmii gmii2rgmii(
    /* input            */.gmii_tx_clk      (gmii_txclk     ), //GMII 发送时钟
    /* input            */.gmii_tx_en       (gmii_txen      ), //GMII 发送数据使能信号
    /* input   [7:0]    */.gmii_txd         (gmii_txdata    ), //GMII 发送数据
    /* output           */.rgmii_txc        (rgmii_txclk    ), //RGMII 发送时钟 
    /* output reg	    */.rgmii_tx_ctl     (rgmii_txen     ), //RGMII 发送数据控制信号
    /* output  [3:0]    */.rgmii_txd        (rgmii_txdata   )  //RGMII 发送数据
);

ethnernet_rx_top ethnernet_rx_top_inst(
    /*input           */.rst_n           (sys_rst_n     ),
    //用户接口
    /*input           */.clk             (clk_125m      ),   //用户读取数据时钟
    /*input           */.rx_data_req     (0),   //1：请求数据
    /*output  [7:0]   */.rx_data         (),
    /*output          */.rx_data_vld     (),
    /*output  [15:0]  */.rx_data_len     (),   //接收udp报文有效的数据个数
    /*output          */.rx_rdy          (),   //1：接收到了数据     0:没有接收到数据      此处信号对应异步fifo的空信号
    /*output  [47:0]  */.arp_mac         (arp_mac       ),   //ARP报文接收到的源端mac和ip
    /*output  [31:0]  */.arp_ip          (arp_ip        ),   
    /*output          */.arp_req_vld     (arp_req_vld   ),   //arp请求报文有效，需要发送一个arp应答报文
    /*output          */.arp_ack_vld     (arp_ack_vld   ),   //arp应答报文有效，更新目的端mac地址
    //udp_config
    /*input   [47:0]  */.local_mac       (src_mac       ),   //FPGA的MAC
    /*input   [31:0]  */.local_ip        (src_ip        ),   //FPGA的IP
    /*input   [15:0]  */.local_port      (src_port      ),   //FPGA的端口
    /*input   [7:0]   */.gmii_rxdata     (gmii_rxdata   ),
    /*input           */.gmii_rxclk      (gmii_rxclk    ),
    /*input           */.gmii_rxen       (gmii_rxen     ),
    /*input           */.gmii_rxerr      (gmii_rxerr    )
);
wire    rgmii_rxclk_buf;

 iobuf	iobuf_inst (
 	.datain     ( rgmii_rxclk       ),
 	.dataout    ( rgmii_rxclk_buf   )
 	);

rgmii2gmii rgmii2gmii(
    /* output               */.gmii_rx_clk     (gmii_rxclk  ), //GMII 发送时钟
    /* output  reg [7:0]    */.gmii_rxd        (gmii_rxdata ), //GMII 发送数据
    /* output  reg          */.gmii_rx_en      (gmii_rxen   ), //GMII 发送数据使能信号
    /* output  reg          */.gmii_rx_err     (gmii_rxerr  ),
    /* input                */.rgmii_rxclk     (rgmii_rxclk_buf ), //RGMII 发送时钟 
    /* input  	    	    */.rgmii_rx_ctl    (rgmii_rxen      ), //RGMII 发送数据控制信号
    /* input       [3:0]    */.rgmii_rxd       (rgmii_rxdata    )  //RGMII 发送数据
);

endmodule