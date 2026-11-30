/**************************************************************
@File    :   udp_top.v
@Time    :   2023/04/10 20:30:28
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   GB2312 
@Function:    
**************************************************************/
module udp_top(
    input           clk         ,       //晶振提供的50M时钟
    input           rst_n       ,

    input   [3:0]   rgmii_rxdata,
    input           rgmii_rxclk ,
    input           rgmii_rxen  ,

    output  [3:0]   rgmii_txdata,
    output          rgmii_txclk ,
    output          rgmii_txen  
);

    wire            clk_125m        ;
    wire            sys_rst_n       ;

(* Mark_debug = "TRUE" *) wire    [7:0]   gmii_txdata     ;
(* Mark_debug = "TRUE" *) wire            gmii_txclk      ;
(* Mark_debug = "TRUE" *) wire            gmii_txen       ;
(* Mark_debug = "TRUE" *) wire            gmii_txerr      ; 

(* Mark_debug = "TRUE" *) wire    [7:0]   gmii_rxdata     ;
(* Mark_debug = "TRUE" *) wire            gmii_rxclk      ;
(* Mark_debug = "TRUE" *) wire            gmii_rxen       ;
(* Mark_debug = "TRUE" *) wire            gmii_rxerr      ; 

(* Mark_debug = "TRUE" *) wire          tx_start          ;
(* Mark_debug = "TRUE" *) wire  [7:0]   tx_data           ;
(* Mark_debug = "TRUE" *) wire          tx_data_vld       ;
(* Mark_debug = "TRUE" *) wire  [15:0]  tx_data_len       ;
(* Mark_debug = "TRUE" *) wire          tx_rdy            ;

(* Mark_debug = "TRUE" *) wire          rx_data_req       ;
(* Mark_debug = "TRUE" *) wire  [7:0]   rx_data           ;
(* Mark_debug = "TRUE" *) wire          rx_data_vld       ;
(* Mark_debug = "TRUE" *) wire  [15:0]  rx_data_len       ;
(* Mark_debug = "TRUE" *) wire          rx_rdy            ;

    wire        clk_200m;

mmcm mmcm_inst(
        .clk_125    (clk_125m   ),     // output clk_125
        .clk_200    (clk_200m   ),     // output clk_200
        .resetn     (rst_n      ), // input resetn
        .locked     (sys_rst_n  ),       // output locked
        .clk_50m    (clk        )
);

//用于仿真测试使用
// txdata_gen txdata_gen(
//     /*input               */.clk         (clk_125m          ),   //125m
//     /*input               */.rst_n       (sys_rst_n         ),
//     /*output  reg         */.tx_start    (tx_start          ),
//     /*output      [7:0]   */.tx_data     (tx_data           ),
//     /*output              */.tx_data_vld (tx_data_vld       ),
//     /*output      [15:0]  */.tx_data_len (tx_data_len       ),
//     /*input               */.tx_rdy      (tx_rdy            )
// );

udp_tx_top udp_tx_top_inst (
    /*input               */.clk         (clk_125m              ),       //gmii工作时钟  125M
    /*input               */.rst_n       (sys_rst_n             ),
    /*input               */.tx_start    (tx_start              ),
    /*input   [7:0]       */.tx_data     (tx_data               ),
    /*input               */.tx_data_vld (tx_data_vld           ),
    /*input   [15:0]      */.tx_data_len (tx_data_len           ),   //需要发送数据的长度，在rdy和start同时为高电平时锁存数据
    /*output              */.tx_rdy      (tx_rdy                ),   //1：上次的数据已经发送完成     0:还在发送上次的数据
    /*input   [47:0]      */.dst_mac     (48'hD4_93_90_17_C7_FA ),   //目的MAC
    /*input   [31:0]      */.dst_ip      (32'hC0_A8_01_C8       ),   //目的IP   192.168.1.200
    /*input   [15:0]      */.dst_port    (32'h1388              ),   //目的端口 5000
    /*input   [47:0]      */.src_mac     (48'h12_34_56_78_9a_bc ),   //源端MAC
    /*input   [31:0]      */.src_ip      (32'hC0_A8_01_64       ),   //源端IP   192.168.1.100
    /*input   [15:0]      */.src_port    (32'h1770              ),   //源端端口 6000
    /*output  reg [7:0]   */.gmii_txdata (gmii_txdata           ),
    /*output              */.gmii_txclk  (gmii_txclk            ),
    /*output              */.gmii_txen   (gmii_txen             ),
    /*output              */.gmii_txerr  (gmii_txerr            )
);

gmii2rgmii gmii2rgmii_inst(
    /*input           */.rst_n          (sys_rst_n      ),
    /*input   [7:0]   */.gmii_txdata    (gmii_txdata    ),
    /*input           */.gmii_txclk     (gmii_txclk     ),
    /*input           */.gmii_txen      (gmii_txen      ),
    /*input           */.gmii_txerr     (gmii_txerr     ),
    /*output  [3:0]   */.rgmii_txdata   (rgmii_txdata   ),
    /*output          */.rgmii_txclk    (rgmii_txclk    ),
    /*output          */.rgmii_txen     (rgmii_txen     )
);

udp_rx_top udp_rx_top_tb(
    /*input           */.rst_n           (sys_rst_n             ),
    //用户接口
    /*input           */.clk             (clk_125m              ),   //用户读取数据时钟
    /*input           */.rx_data_req     (rx_data_req           ),   //1：请求数据
    /*output  [7:0]   */.rx_data         (rx_data               ),
    /*output          */.rx_data_vld     (rx_data_vld           ),
    /*output  [15:0]  */.rx_data_len     (rx_data_len           ),   //需要发送数据的长度，在rdy和start同时为高电平时锁存数据
    /*output          */.rx_rdy          (rx_rdy                ),   //1：接收到了数据     0:没有接收到数据      此处信号对应异步fifo的空信号
    /*//udp_config
    /*input   [47:0]  */.local_mac       (48'h12_34_56_78_9a_bc ),   //FPGA的MAC     仿真阶段，此处的信息应该是模拟PC端的信息        48'hD4_93_90_17_C7_FA
    /*input   [31:0]  */.local_ip        (32'hC0_A8_01_64       ),   //FPGA的IP     32'hC0_A8_01_C8       
    /*input   [15:0]  */.local_port      (32'h1770              ),   //FPGA的端口

    /*input   [7:0]   */.gmii_rxdata     (gmii_rxdata           ),
    /*input           */.gmii_rxclk      (gmii_rxclk            ),
    /*input           */.gmii_rxen       (gmii_rxen             ),
    /*input           */.gmii_rxerr      (gmii_rxerr            )
);

rgmii2gmii rgmii2gmii_inst(
    /*input           */.clk_200m       (clk_200m       ),   //IDELAY2参考时钟
    /*input           */.rst_n          (sys_rst_n      ),
    /*input   [3:0]   */.rgmii_rxdata   (rgmii_rxdata   ),
    /*input           */.rgmii_rxclk    (rgmii_rxclk    ),
    /*input           */.rgmii_rxen     (rgmii_rxen     ),
    /*output  [7:0]   */.gmii_rxdata    (gmii_rxdata    ),
    /*output          */.gmii_rxclk     (gmii_rxclk     ),
    /*output          */.gmii_rxen      (gmii_rxen      ),
    /*output          */.gmii_rxerr     (gmii_rxerr     )
);

udp_data_cache udp_data_cache_inst(
    /*output          */.tx_start        (tx_start      ),
    /*output  [7:0]   */.tx_data         (tx_data       ),
    /*output          */.tx_data_vld     (tx_data_vld   ),
    /*output  [15:0]  */.tx_data_len     (tx_data_len   ),   //需要发送数据的长度，在rdy和start同时为高电平时锁存数据
    /*input           */.tx_rdy          (tx_rdy        ),   //1：上次的数据已经发送完成     0:还在发送上次的数据
    /*output          */.rx_data_req     (rx_data_req   ),   //1：请求数据
    /*input   [7:0]   */.rx_data         (rx_data       ),
    /*input           */.rx_data_vld     (rx_data_vld   ),
    /*input   [15:0]  */.rx_data_len     (rx_data_len   ),   //接收udp报文有效的数据个数
    /*input           */.rx_rdy          (rx_rdy        )    //1：接收到了数据     0:没有接收到数据      此处信号对应异步fifo的空信号
);

endmodule

