/**************************************************************
@File    :   ethnernet_rx_top.v
@Time    :   2023/04/15 10:00:43
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   GB2312 
@Function:   接收UDP报文、ARP请求报文、ARP应答报文
**************************************************************/
module ethnernet_rx_top(
    input           rst_n       ,

    //用户接口
    input           clk             ,   //用户读取数据时钟
    input           rx_data_req     ,   //1：请求数据
    output  [7:0]   rx_data         ,
    output          rx_data_vld     ,
    output  [15:0]  rx_data_len     ,   //接收udp报文有效的数据个数
    output          rx_rdy          ,   //1：接收到了数据     0:没有接收到数据      此处信号对应异步fifo的空信号

    output  [47:0]  arp_mac         ,   //ARP报文接收到的源端mac和ip
    output  [31:0]  arp_ip          ,   
    output          arp_req_vld     ,   //arp请求报文有效，需要发送一个arp应答报文
    output          arp_ack_vld     ,   //arp应答报文有效，更新目的端mac地址

    //udp_config
    input   [47:0]  local_mac       ,   //FPGA的MAC
    input   [31:0]  local_ip        ,   //FPGA的IP
    input   [15:0]  local_port      ,   //FPGA的端口

    input   [7:0]   gmii_rxdata ,
    input           gmii_rxclk  ,
    input           gmii_rxen   ,
    input           gmii_rxerr  
);

    reg	    [9:0]   cnt_num_max     ;
    reg	    [9:0]   cnt_num         ;
    wire		    add_num_cnt     ;
    wire            end_num_cnt     ;	

    wire            fifo_wr_req     ;
    wire            fifo_rd_req     ;
    wire    [7:0]   fifo_rd_data    ;
    wire            fifo_full       ;
    wire            fifo_empty      ;

    reg     [15:0]  mac_type                ;
    localparam      IP_TYPE     =   16'h0800;
    localparam      ARP_TYPE    =   16'h0806;

    reg     [15:0]  arp_type                ;
    localparam      ARP_REQ     =   16'd1   ;
    localparam      ARP_ACK     =   16'd2   ;

    reg     [47:0]  arp_src_mac         ;   //接收ARP报文中的源端MAC
    reg     [31:0]  arp_src_ip          ;   //接收ARP报文中的源端IP
    reg     [31:0]  arp_dst_ip          ;   //接收到的目的IP

//帧数据
    reg     [47:0]  rev_mac         ;   //接收到的目的MAC
    reg     [31:0]  rev_ip          ;   //接收到的目的IP
    reg     [15:0]  rev_port        ;   //接收到的目的端口号
    reg     [15:0]  rev_data_len    ;   //接收数据帧udp有效数据的长度
    wire    [15:0]  real_data_len   ;   //实际的数据长度，接收到的数据长度-UDP头部字节数（8）

    reg     [2:0]   frame_err       ;   //帧数据错误信号
    wire            foce_rst        ;   //用于强制复位fifo，清空接收的数据

/**************************************************************
                        前导码序列检测
**************************************************************/
//需要连续识别到7个55和一个d5
    reg     [3:0]   pream_cnt;
    wire            sfm_succeed;

    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            pream_cnt <= 0;
        else if(gmii_rxdata == 8'h55)
            pream_cnt <= pream_cnt + 1;
        else
            pream_cnt <= 0;

    //检测帧起始界定符成功
    assign sfm_succeed = pream_cnt == 7 && gmii_rxdata == 8'hd5;

/**************************************************************
                        状态机
**************************************************************/
    reg     [3:0]   state;

    localparam      IDLE        =   4'd0    ,
                    MAC_HEAD    =   4'd1    ,   //接收帧数据的目的MAC，比完整的MAC头部少了前导码+帧开始界定符

                    ARP         =   4'd6    ,   //ARP协议
                    IP_HEAD     =   4'd2    ,
                    UDP_HEAD    =   4'd3    ,
                    UDP_DATA    =   4'd4    ,
                    CRC         =   4'd5    ;

    wire            idle2mac_head           ;
    wire            mac_head2ip_head        ;
    wire            mac_head2arp            ;

    wire            arp2crc                 ;

    wire            ip_head2udp_head        ;
    wire            udp_head2udp_data       ;
    wire            udp_data2crc            ;
    wire            crc2idle                ;

    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            state <= IDLE;
        else case(state)
            IDLE    :   if(idle2mac_head)
                            state <= MAC_HEAD;

            MAC_HEAD:   if(mac_head2ip_head)
                            state <= IP_HEAD;
                        else if(mac_head2arp)
                            state <= ARP;

            ARP     :   if(arp2crc)
                            state <= CRC;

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

    assign idle2mac_head        = state == IDLE         && sfm_succeed;     //成功接收到了帧起始界定符
    assign mac_head2ip_head     = state == MAC_HEAD     && end_num_cnt && /* mac_type == IP_TYPE */  mac_type[15:8] == IP_TYPE[15:8] && gmii_rxdata == 8'h00;
    assign mac_head2arp         = state == MAC_HEAD     && end_num_cnt && /* mac_type == ARP_TYPE */  mac_type[15:8] == ARP_TYPE[15:8] && gmii_rxdata == 8'h06; 
    assign arp2crc              = state == ARP          && end_num_cnt;

    assign ip_head2udp_head     = state == IP_HEAD      && end_num_cnt;
    assign udp_head2udp_data    = state == UDP_HEAD     && end_num_cnt;
    assign udp_data2crc         = state == UDP_DATA     && end_num_cnt;
    assign crc2idle             = state == CRC          && end_num_cnt;

/**************************************************************
                        数据计数器
**************************************************************/
    always@(posedge gmii_rxclk or negedge rst_n)	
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
            MAC_HEAD    :   cnt_num_max = 14;   //MAC头部包含了14个字节的数据   目的MAC（6）+ 源端MAC（6）+ MAC类型（2）
            ARP         :   cnt_num_max = 46;   //68-14（MAC头）-8（前导码+SFD）=46
            IP_HEAD     :   cnt_num_max = 20;   //IP首部一共5个32bit，累计20个字节 5*4
            UDP_HEAD    :   cnt_num_max = 8;
            UDP_DATA    :   cnt_num_max = real_data_len;    //实际的UDP数据个数
            CRC         :   cnt_num_max = 4;
            default     :   cnt_num_max = 1;
        endcase

/**************************************************************
                    提取帧中有效的数据
**************************************************************/
//提取目标MAC
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            rev_mac <= 'd0;
        else if(state == MAC_HEAD)
            case(cnt_num)
                0   :   rev_mac[47:40]  <= gmii_rxdata;
                1   :   rev_mac[39:32]  <= gmii_rxdata;
                2   :   rev_mac[31:24]  <= gmii_rxdata;
                3   :   rev_mac[23:16]  <= gmii_rxdata;
                4   :   rev_mac[15:8]   <= gmii_rxdata;
                5   :   rev_mac[7:0]    <= gmii_rxdata;
                default : ;
            endcase

//提起MAC包的协议类型，判断是IP协议还是ARP协议
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            mac_type <= 'd0;
        else if(state == MAC_HEAD)
            case(cnt_num)
                12  :   mac_type[15:8]   <= gmii_rxdata;
                13  :   mac_type[7:0]    <= gmii_rxdata;
            endcase

//判断ARP包的类型，ARP请求/ARP应答
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            arp_type <= 'd0;
        else if(state == ARP)
            case(cnt_num)
                6   :   arp_type[15:8]   <= gmii_rxdata;
                7   :   arp_type[7:0]    <= gmii_rxdata;
            endcase

//接收ARP报文的所有地址信息
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n) begin
            arp_src_mac <= 'd0;
            arp_src_ip  <= 'd0;
            arp_dst_ip  <= 'd0;
        end
        else if(state == ARP)
            case(cnt_num)
                8   :   arp_src_mac[47:40]  <= gmii_rxdata;
                9   :   arp_src_mac[39:32]  <= gmii_rxdata;
                10  :   arp_src_mac[31:24]  <= gmii_rxdata;
                11  :   arp_src_mac[23:16]  <= gmii_rxdata;
                12  :   arp_src_mac[15:8]   <= gmii_rxdata;
                13  :   arp_src_mac[7:0]    <= gmii_rxdata;
                14  :   arp_src_ip[31:24]   <= gmii_rxdata;
                15  :   arp_src_ip[23:16]   <= gmii_rxdata;
                16  :   arp_src_ip[15:8]    <= gmii_rxdata;
                17  :   arp_src_ip[7:0]     <= gmii_rxdata;

                24  :   arp_dst_ip[31:24]   <= gmii_rxdata;
                25  :   arp_dst_ip[23:16]   <= gmii_rxdata;
                26  :   arp_dst_ip[15:8]    <= gmii_rxdata;
                27  :   arp_dst_ip[7:0]     <= gmii_rxdata;
            endcase

//提取目标IP
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            rev_ip <= 'd0;
        else if(state == IP_HEAD)
            case(cnt_num)
                16  :   rev_ip[31:24]  <= gmii_rxdata;
                17  :   rev_ip[23:16]  <= gmii_rxdata;
                18  :   rev_ip[15:8]   <= gmii_rxdata;
                19  :   rev_ip[7:0]    <= gmii_rxdata;
                default : ;
            endcase

//提取目的端口号
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            rev_port <= 'd0;
        else if(state == UDP_HEAD)
            case(cnt_num)
                2   :   rev_port[15:8]  <= gmii_rxdata;
                3   :   rev_port[7:0]   <= gmii_rxdata;
                default : ;
            endcase

//提取有效数据个数，其中包含了udp头部数据的8个字节
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            rev_data_len <= 'd0;
        else if(state == UDP_HEAD)
            case(cnt_num)
                4   :   rev_data_len[15:8]  <= gmii_rxdata;
                5   :   rev_data_len[7:0]   <= gmii_rxdata;
                default : ;
            endcase

    assign real_data_len = rev_data_len - 8;

/**************************************************************
                        帧校验
**************************************************************/
//判断接收的帧数据是不是本机的
    always@(posedge gmii_rxclk or negedge rst_n)
        if(!rst_n)
            frame_err <= 0;
        else if(state == UDP_DATA) begin       //在接收udp数据阶段，开始判断帧 
            if( rev_mac != local_mac)
                frame_err <= 1;
            else if(rev_ip != local_ip)
                frame_err <= 2;
            else if(rev_port != local_port)
                frame_err <= 3;
        end
        else if(crc2idle)
            frame_err <= 0;

    assign foce_rst = frame_err != 0;

/**************************************************************
                    缓存接收到的数据   
**************************************************************/
//altera async fifo
    udp_rx_fifo	udp_rx_fifo_inst (
        .aclr       ( ~rst_n || foce_rst    ),
        .data       ( gmii_rxdata           ),
        .rdclk      ( clk                   ),
        .rdreq      ( fifo_rd_req           ),
        .wrclk      ( gmii_rxclk            ),
        .wrreq      ( fifo_wr_req           ),
        .q          ( fifo_rd_data          ),
        .rdempty    ( fifo_empty            ),
        .wrfull     ( fifo_full             )
	);

    assign fifo_wr_req = state == UDP_DATA && ~fifo_full;
    assign fifo_rd_req = rx_data_req && ~fifo_empty;


/**************************************************************
                        模块输出
**************************************************************/

    assign arp_mac      = arp_src_mac;
    assign arp_ip       = arp_src_ip;
    assign arp_req_vld  = crc2idle && arp_dst_ip == local_ip && arp_type == ARP_REQ;
    assign arp_ack_vld  = crc2idle && arp_dst_ip == local_ip && arp_type == ARP_ACK;


    assign rx_rdy       = ~fifo_empty && ~foce_rst;  //fifo中的数据不为空，且帧校验正确，没有强制复位fifo
    assign rx_data      = fifo_rd_data;
    assign rx_data_vld  = rx_data_req;

    assign rx_data_len  = real_data_len;


endmodule

