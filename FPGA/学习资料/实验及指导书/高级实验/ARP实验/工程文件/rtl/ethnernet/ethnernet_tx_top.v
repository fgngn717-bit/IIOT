/**************************************************************
@File    :   ethnernet_tx_top.v
@Time    :   2023/04/15 10:03:22
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   GB2312 
@Function:   将需要发送的数据按照UDP报文的格式，通过GMII接口发送出去
             未开启UDP校验和的计算
             发送ARP请求报文、ARP应答报文
             在发送arp应答报文时，回应的是源端的MAC、IP
**************************************************************/
module ethnernet_tx_top (
    input           clk         ,       //gmii工作时钟  125M
    input           rst_n       ,

    //用户接口
    input           tx_start        ,
    input   [7:0]   tx_data         ,
    input           tx_data_vld     ,
    input   [15:0]  tx_data_len     ,   //需要发送数据的长度，在rdy和start同时为高电平时锁存数据
    output          tx_rdy          ,   //1：上次的数据已经发送完成     0:还在发送上次的数据

    //arp
    input           arp_req         ,   //需要FPGA发送一次arp请求报文
    input           arp_ack         ,   //需要FPGA发送一次arp应答报文

    //udp_config
    input   [47:0]  dst_mac         ,   //目的MAC
    input   [31:0]  dst_ip          ,   //目的IP
    input   [15:0]  dst_port        ,   //目的端口

    input   [47:0]  src_mac         ,   //源端MAC
    input   [31:0]  src_ip          ,   //源端IP
    input   [15:0]  src_port        ,   //源端端口

    output  [7:0]   gmii_txdata ,
    output          gmii_txclk  ,
    output          gmii_txen   ,
    output          gmii_txerr  
);


//MAC头相关定义
    localparam      PREAMBLE    =   8'h55       ,       //MAC前导码
                    SFD         =   8'hD5       ,       //帧起始界定符
                    IP_TYPE     =   16'h0800    ,       //IP协议
                    ARP_TYPE    =   16'h0806    ;       //ARP协议类型

//IP头相关定义
    localparam      IP_VER          =   4'd4        ,       //IPV4
                    IP_HEAD_LEN     =   4'd5        ,       //IP首部一共包含了5个32bit
                    IP_SERVER       =   8'h00       ,       //服务类型 未使用
                    IP_LOG          =   16'h0000    ,       //分段标识
                    IP_LABEL_RSV    =   1'b0        ,       //标记，保留
                    IP_LABEL_DF     =   1'b0        ,       //标记，是否分段
                    IP_LABEL_MF     =   1'b0        ,       //标记，是否有后续片段
                    IP_OFFSET       =   13'd0       ,       //分段偏移
                    IP_LIFE_TIME    =   8'd40       ,       //生存时间
                    IP_PROTOCOL     =   8'h11       ;       //IP协议类型，UDP

    wire    [15:0]  ip_sum_len      ;   //ip协议总长度，整个IP数据包的长度(包括协议头部和数据),以太网协议规定了一个帧中数据的长度(46~1500Byte)
    wire    [15:0]  ip_check_sum    ;   //IP首部校验和

    localparam      IP_HEAD_LEN_BYTE    =   20          ;       //IP头部一共20个字节

//ARP相关定义
    localparam      HARDWAVE_TYPE   =   16'd1       ,   //硬件类型
                    POR_TYPE        =   16'h0800    ,   //协议类型
                    HARDWAVE_LEN    =   8'd6        ,   //MAC地址字节数
                    POR_LEN         =   8'd4        ,   //IP地址字节数
                    OP_REQ          =   16'd1       ,   //操作码，ARP请求
                    OP_ACK          =   16'd2       ;   //操作码，ARP应答

//UDP头部相关定义
    wire    [15:0]  udp_sum_len     ;   //udp长度，包含udp头部和udp数据的字节长度
    wire    [15:0]  udp_check_sum   ;   //udp校验和，此选项是可选的

    assign udp_check_sum = 16'd0;

    localparam      UDP_HEAD_LEN_BYTE   =   8           ;       //UDP头部一共8个字节


    reg	    [9:0]   cnt_num_max     ;
    reg	    [9:0]   cnt_num         ;
    wire		    add_num_cnt     ;
    wire            end_num_cnt     ;	

    reg     [15:0]  tx_data_len_r   ;

    reg     [7:0]   eth_tx_data     ;

    wire            fifo_wr_req     ;
    wire            fifo_rd_req     ;
    wire    [7:0]   fifo_rd_data    ;
    wire            fifo_full       ;
    wire            fifo_empty      ;

    wire    [7:0]   udp_tx_data     ;

//CRC计算相关变量
    wire            crc_init        ;
    reg             crc_en          ;
    wire    [7:0]   crc_clc_data    ;   //需要参与CRC计算的数据
    wire    [31:0]  crc_result      ;   //CRC计算的结果

/**************************************************************
                        状态机
**************************************************************/
    reg     [3:0]   state;

    localparam      IDLE        =   4'd0    ,
                    ARP_ACK     =   4'd1    ,
                    ARP_REQ     =   4'd2    ,

                    MAC_HEAD    =   4'd3    ,   //发送MAC头部数据
                    IP_HEAD     =   4'd4    ,
                    UDP_HEAD    =   4'd5    ,
                    UDP_DATA    =   4'd6    ,
                    FILL_DATA   =   4'd7    ,   //发送填充数据
                    CRC         =   4'd8    ;

    wire            idle2mac_head           ;
    wire            idle2arp_ack            ;
    wire            idle2arp_req            ;

    wire            arp_ack2crc             ;
    wire            arp_req2crc             ;

    wire            mac_head2ip_head        ;
    wire            ip_head2udp_head        ;
    wire            udp_head2udp_data       ;
    wire            udp_data2crc            ;
    wire            crc2idle                ;

    always@(posedge clk or negedge rst_n)
        if(!rst_n)
            state <= IDLE;
        else case(state)
            IDLE    :   if(idle2mac_head)
                            state <= MAC_HEAD;
                        else if(idle2arp_ack)
                            state <= ARP_ACK;
                        else if(idle2arp_req)
                            state <= ARP_REQ;
            
            ARP_ACK :   if(arp_ack2crc)
                            state <= CRC;

            ARP_REQ :   if(arp_req2crc)
                            state <= CRC;

            MAC_HEAD:   if(mac_head2ip_head)
                            state <= IP_HEAD;

            IP_HEAD :   if(ip_head2udp_head)
                            state <= UDP_HEAD;

            UDP_HEAD:   if(udp_head2udp_data)
                            state <= UDP_DATA;
            
            UDP_DATA:   if(udp_data2crc)
                            state <= CRC;
            
            CRC     :   if(crc2idle)
                            state <= IDLE;

            default :   state <= IDLE;
        endcase

    assign idle2mac_head        = state == IDLE         && tx_start;    //发送udp报文
    assign idle2arp_ack         = state == IDLE         && arp_ack;     //发送arp应答报文
    assign idle2arp_req         = state == IDLE         && arp_req;     //发送arp请求报文

//arp报文部分
    assign arp_ack2crc          = state == ARP_ACK      && end_num_cnt;
    assign arp_req2crc          = state == ARP_REQ      && end_num_cnt;

//udp报文部分
    assign mac_head2ip_head     = state == MAC_HEAD     && end_num_cnt;
    assign ip_head2udp_head     = state == IP_HEAD      && end_num_cnt;
    assign udp_head2udp_data    = state == UDP_HEAD     && end_num_cnt;
    assign udp_data2crc         = state == UDP_DATA     && end_num_cnt;

//CRC
    assign crc2idle             = state == CRC          && end_num_cnt;

/**************************************************************
                        锁存发送信息
**************************************************************/
    always@(posedge clk or negedge rst_n)
        if(!rst_n)
            tx_data_len_r <= 'd0;
        else if(tx_start && tx_rdy)
            tx_data_len_r <= tx_data_len;

    assign ip_sum_len = tx_data_len_r + IP_HEAD_LEN_BYTE + UDP_HEAD_LEN_BYTE;     //IP包长度=IP头部长度+UDP头长度+有效数据
    assign udp_sum_len = tx_data_len_r + UDP_HEAD_LEN_BYTE;

/**************************************************************
                        数据计数器
**************************************************************/
    always@(posedge clk or negedge rst_n)	
        if(!rst_n)								
            cnt_num <= 'd0;						
        else    if(add_num_cnt) begin				
            if(end_num_cnt)						
                cnt_num <= 'd0;  				
            else									
                cnt_num <= cnt_num + 1'b1;		
        end											
    assign add_num_cnt = state != IDLE ;
    assign end_num_cnt = add_num_cnt && cnt_num == cnt_num_max - 1;

    always@(*)
        case(state)
            ARP_REQ     :   cnt_num_max = 68;   //前导码（7）+ 帧起始界定符（1）+ 目的MAC（6）+ 源端MAC（6）+ MAC类型（2）+ ARP数据（28）+ 填充数据（18）= 68
            ARP_ACK     :   cnt_num_max = 68;
            MAC_HEAD    :   cnt_num_max = 22;   //MAC头部包含了22个字节的数据   前导码（7）+ 帧起始界定符（1）+ 目的MAC（6）+ 源端MAC（6）+ MAC类型（2）
            IP_HEAD     :   cnt_num_max = 20;   //IP首部一共5个32bit，累计20个字节 5*4
            UDP_HEAD    :   cnt_num_max = 8;
            UDP_DATA    :   cnt_num_max = tx_data_len_r;
            CRC         :   cnt_num_max = 4;
            default     :   cnt_num_max = 1;
        endcase

/**************************************************************
                        发送数据
**************************************************************/
    always@(*)
        case(state)
            ARP_REQ     :   case(cnt_num)                                       //发送ARP请求报文
                                0,1,2,3,4,5,6   :   eth_tx_data = PREAMBLE;     //7个字节的前导码
                                7               :   eth_tx_data = SFD;
                                8               :   eth_tx_data = 8'hff;        //发送广播MAC地址
                                9               :   eth_tx_data = 8'hff;
                                10              :   eth_tx_data = 8'hff;
                                11              :   eth_tx_data = 8'hff;
                                12              :   eth_tx_data = 8'hff;
                                13              :   eth_tx_data = 8'hff;
                                14              :   eth_tx_data = src_mac[47:40];   //发送本机MAC地址
                                15              :   eth_tx_data = src_mac[39:32];
                                16              :   eth_tx_data = src_mac[31:24];
                                17              :   eth_tx_data = src_mac[23:16];
                                18              :   eth_tx_data = src_mac[15:8];
                                19              :   eth_tx_data = src_mac[7:0];
                                20              :   eth_tx_data = ARP_TYPE[15:8];    //发送协议类型，ARP
                                21              :   eth_tx_data = ARP_TYPE[7:0];
                                22              :   eth_tx_data = HARDWAVE_TYPE[15:8];   //硬件类型
                                23              :   eth_tx_data = HARDWAVE_TYPE[7:0];
                                24              :   eth_tx_data = POR_TYPE[15:8];   //协议类型
                                25              :   eth_tx_data = POR_TYPE[7:0];
                                26              :   eth_tx_data = HARDWAVE_LEN[7:0];    //MAC地址长度
                                27              :   eth_tx_data = POR_LEN[7:0];         //IP地址长度
                                28              :   eth_tx_data = OP_REQ[15:8];    //OP模式，ARP请求：1
                                29              :   eth_tx_data = OP_REQ[7:0];
                                30              :   eth_tx_data = src_mac[47:40];   //源端MAC地址，FPGA的MAC
                                31              :   eth_tx_data = src_mac[39:32];
                                32              :   eth_tx_data = src_mac[31:24];
                                33              :   eth_tx_data = src_mac[23:16];
                                34              :   eth_tx_data = src_mac[15:8];
                                35              :   eth_tx_data = src_mac[7:0];
                                36              :   eth_tx_data = src_ip[31:24];
                                37              :   eth_tx_data = src_ip[23:16];
                                38              :   eth_tx_data = src_ip[15:8];
                                39              :   eth_tx_data = src_ip[7:0];
                                40              :   eth_tx_data = 8'd0;             //ARP请求报文不知道对方的MAC
                                41              :   eth_tx_data = 8'd0;
                                42              :   eth_tx_data = 8'd0;
                                43              :   eth_tx_data = 8'd0;
                                44              :   eth_tx_data = 8'd0;
                                45              :   eth_tx_data = 8'd0;
                                46              :   eth_tx_data = dst_ip[31:24];
                                47              :   eth_tx_data = dst_ip[23:16];
                                48              :   eth_tx_data = dst_ip[15:8];
                                49              :   eth_tx_data = dst_ip[7:0];
                                default         :   eth_tx_data = 8'd0;             //其他情况发送填充数据8'h00
                            endcase
            
            ARP_ACK     :   case(cnt_num)                                       //发送ARP应答报文
                                0,1,2,3,4,5,6   :   eth_tx_data = PREAMBLE;     //7个字节的前导码
                                7               :   eth_tx_data = SFD;
                                8               :   eth_tx_data = dst_mac[47:40];   //发送应答报文时，已经知道了目的MAC地址
                                9               :   eth_tx_data = dst_mac[39:32];
                                10              :   eth_tx_data = dst_mac[31:24];
                                11              :   eth_tx_data = dst_mac[23:16];
                                12              :   eth_tx_data = dst_mac[15:8];
                                13              :   eth_tx_data = dst_mac[7:0];
                                14              :   eth_tx_data = src_mac[47:40];   //发送本机MAC地址
                                15              :   eth_tx_data = src_mac[39:32];
                                16              :   eth_tx_data = src_mac[31:24];
                                17              :   eth_tx_data = src_mac[23:16];
                                18              :   eth_tx_data = src_mac[15:8];
                                19              :   eth_tx_data = src_mac[7:0];
                                20              :   eth_tx_data = ARP_TYPE[15:8];    //发送协议类型，ARP
                                21              :   eth_tx_data = ARP_TYPE[7:0];
                                22              :   eth_tx_data = HARDWAVE_TYPE[15:8];   //硬件类型
                                23              :   eth_tx_data = HARDWAVE_TYPE[7:0];
                                24              :   eth_tx_data = POR_TYPE[15:8];   //协议类型
                                25              :   eth_tx_data = POR_TYPE[7:0];
                                26              :   eth_tx_data = HARDWAVE_LEN[7:0];    //MAC地址长度
                                27              :   eth_tx_data = POR_LEN[7:0];         //IP地址长度
                                28              :   eth_tx_data = OP_ACK[15:8];    //OP模式，ARP应答：2
                                29              :   eth_tx_data = OP_ACK[7:0];
                                30              :   eth_tx_data = src_mac[47:40];   //源端MAC地址，FPGA的MAC
                                31              :   eth_tx_data = src_mac[39:32];
                                32              :   eth_tx_data = src_mac[31:24];
                                33              :   eth_tx_data = src_mac[23:16];
                                34              :   eth_tx_data = src_mac[15:8];
                                35              :   eth_tx_data = src_mac[7:0];
                                36              :   eth_tx_data = src_ip[31:24];
                                37              :   eth_tx_data = src_ip[23:16];
                                38              :   eth_tx_data = src_ip[15:8];
                                39              :   eth_tx_data = src_ip[7:0];
                                40              :   eth_tx_data = dst_mac[47:40];   //ARP请求报文不知道对方的MAC
                                41              :   eth_tx_data = dst_mac[39:32];
                                42              :   eth_tx_data = dst_mac[31:24];
                                43              :   eth_tx_data = dst_mac[23:16];
                                44              :   eth_tx_data = dst_mac[15:8];
                                45              :   eth_tx_data = dst_mac[7:0];
                                46              :   eth_tx_data = dst_ip[31:24];
                                47              :   eth_tx_data = dst_ip[23:16];
                                48              :   eth_tx_data = dst_ip[15:8];
                                49              :   eth_tx_data = dst_ip[7:0];
                                default         :   eth_tx_data = 8'd0;             //其他情况发送填充数据8'h00
                            endcase

            MAC_HEAD    :   case(cnt_num)
                                0,1,2,3,4,5,6   :   eth_tx_data = PREAMBLE;    //7个字节的前导码
                                7               :   eth_tx_data = SFD;
                                8               :   eth_tx_data = dst_mac[47:40];
                                9               :   eth_tx_data = dst_mac[39:32];
                                10              :   eth_tx_data = dst_mac[31:24];
                                11              :   eth_tx_data = dst_mac[23:16];
                                12              :   eth_tx_data = dst_mac[15:8];
                                13              :   eth_tx_data = dst_mac[7:0];
                                14              :   eth_tx_data = src_mac[47:40];
                                15              :   eth_tx_data = src_mac[39:32];
                                16              :   eth_tx_data = src_mac[31:24];
                                17              :   eth_tx_data = src_mac[23:16];
                                18              :   eth_tx_data = src_mac[15:8];
                                19              :   eth_tx_data = src_mac[7:0];
                                20              :   eth_tx_data = IP_TYPE[15:8];
                                21              :   eth_tx_data = IP_TYPE[7:0];
                                default         :   eth_tx_data = 8'd0;
                            endcase
                
            IP_HEAD     :   case(cnt_num)
                                0               :   eth_tx_data = {IP_VER,IP_HEAD_LEN};
                                1               :   eth_tx_data = IP_SERVER;
                                2               :   eth_tx_data = ip_sum_len[15:8];    //总长度
                                3               :   eth_tx_data = ip_sum_len[7:0];
                                4               :   eth_tx_data = IP_LOG[15:8];
                                5               :   eth_tx_data = IP_LOG[7:0];
                                6               :   eth_tx_data = {IP_LABEL_RSV,IP_LABEL_DF,IP_LABEL_MF,IP_OFFSET[12:8]};
                                7               :   eth_tx_data = IP_OFFSET[7:0];
                                8               :   eth_tx_data = IP_LIFE_TIME[7:0];   //生存时间
                                9               :   eth_tx_data = IP_PROTOCOL[7:0];    //协议类型
                                10              :   eth_tx_data = ip_check_sum[15:8];
                                11              :   eth_tx_data = ip_check_sum[7:0];
                                12              :   eth_tx_data = src_ip[31:24];
                                13              :   eth_tx_data = src_ip[23:16];
                                14              :   eth_tx_data = src_ip[15:8];
                                15              :   eth_tx_data = src_ip[7:0];
                                16              :   eth_tx_data = dst_ip[31:24];
                                17              :   eth_tx_data = dst_ip[23:16];
                                18              :   eth_tx_data = dst_ip[15:8];
                                19              :   eth_tx_data = dst_ip[7:0];
                                default         :   eth_tx_data = 8'd0;
                            endcase
            
            UDP_HEAD    :   case(cnt_num)
                                0               :   eth_tx_data = src_port[15:8];
                                1               :   eth_tx_data = src_port[7:0];
                                2               :   eth_tx_data = dst_port[15:8];
                                3               :   eth_tx_data = dst_port[7:0];
                                4               :   eth_tx_data = udp_sum_len[15:8];
                                5               :   eth_tx_data = udp_sum_len[7:0];
                                6               :   eth_tx_data = udp_check_sum[15:8];
                                7               :   eth_tx_data = udp_check_sum[7:0];
                                default         :   eth_tx_data = 8'd0;
                            endcase

            UDP_DATA    :   eth_tx_data = udp_tx_data;

            CRC         :   case(cnt_num)
                                0               :   eth_tx_data = crc_result[7:0];
                                1               :   eth_tx_data = crc_result[15:8];
                                2               :   eth_tx_data = crc_result[23:16];
                                3               :   eth_tx_data = crc_result[31:24];
                                default         :   eth_tx_data = 8'd0;
                            endcase

            default     :   eth_tx_data = 8'd0;
        endcase

/**************************************************************
                        缓存数据
**************************************************************/
    udp_tx_fifo	udp_tx_fifo_inst (
        .aclr       ( ~rst_n        ),
        .clock      ( clk           ),
        .data       ( tx_data       ),
        .rdreq      ( fifo_rd_req   ),
        .wrreq      ( fifo_wr_req   ),
        .empty      ( fifo_empty    ),
        .full       ( fifo_full     ),
        .q          ( fifo_rd_data  )
	);

    assign fifo_wr_req  = tx_data_vld && !fifo_full;
    assign fifo_rd_req  = state == UDP_DATA && !fifo_empty;  //处于发送UDP数据的状态，并且fifo非空

    assign udp_tx_data = fifo_empty? 8'd0 : fifo_rd_data;   //如果fifo中没有数据，就会发送填充数据0


/**************************************************************
                    计算IP首部校验和
**************************************************************/
    check_sum check_sum_inst(
        /*input           */.clk             (clk           ),
        /*input           */.rst_n           (rst_n         ),
        /*input   [3:0]   */.ip_ver          (IP_VER        ),   //IP版本
        /*input   [3:0]   */.ip_head_led     (IP_HEAD_LEN   ),   //IP首部长度
        /*input   [7:0]   */.ip_server       (IP_SERVER     ),   //服务类型
        /*input   [15:0]  */.ip_sum_len      (ip_sum_len    ),   //总长度
        /*input   [15:0]  */.ip_log          (IP_LOG        ),   //分段标识
        /*input   [2:0]   */.ip_label        ({IP_LABEL_RSV,IP_LABEL_DF,IP_LABEL_MF}),   //标记
        /*input   [12:0]  */.ip_offset       (IP_OFFSET     ),   //分段偏移
        /*input   [7:0]   */.ip_life_time    (IP_LIFE_TIME  ),   //生存时间
        /*input   [7:0]   */.ip_protocol     (IP_PROTOCOL   ),   //协议类型
        /*input   [31:0]  */.src_ip          (src_ip        ),   //源端IP
        /*input   [31:0]  */.dst_ip          (dst_ip        ),   //目的IP
        /*output  [15:0]  */.ip_check_sum    (ip_check_sum  )
    );

/**************************************************************
                        计算CRC
**************************************************************/
    crc32_d8 crc32_d8_tx_inst(
    /*input           */.clk         (clk           ),
    /*input           */.reset_n     (rst_n         ),
    /*input    [7:0]  */.data        (crc_clc_data  ),
    /*input           */.crc_init    (crc_init      ),
    /*input           */.crc_en      (crc_en        ),
    /*output   [31:0] */.crc_result  (crc_result    )
    );
    
    //需要进行CRC校验的数据不包含前导码、帧开始界定符、FSC段的数据
    assign crc_clc_data = crc_en? eth_tx_data : 8'd0;
    assign crc_init     = (state == MAC_HEAD || state == ARP_REQ || state == ARP_ACK) && cnt_num == 7;    //在需要计算的CRC数据有效的前一个时钟周期有效，复位CRC计算模块

    always@(posedge clk or negedge rst_n)
        if(!rst_n)
            crc_en <= 0;
        else if(crc_init)
            crc_en <= 1;
        else if((state == UDP_DATA || state == ARP_REQ || state == ARP_ACK) && end_num_cnt)
            crc_en <= 0;

/**************************************************************
                        模块输出
**************************************************************/

    assign tx_rdy       = state == IDLE;

    assign gmii_txdata  = eth_tx_data;
    assign gmii_txclk   = clk;
    assign gmii_txen    = ~tx_rdy;
    assign gmii_txerr   = 0;

endmodule

