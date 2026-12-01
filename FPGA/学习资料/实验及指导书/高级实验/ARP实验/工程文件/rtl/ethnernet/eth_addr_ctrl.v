/**************************************************************
@File    :   eth_addr_ctrl.v
@Time    :   2023/05/05 10:56:41
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   UTF-8 
@Function:    
**************************************************************/
module eth_addr_ctrl(
    input           clk     ,
    input           rst_n   ,

    input           arp_ack ,
    input   [47:0]  arp_mac ,   //更新的目的MAC地址

    output  [47:0]  dst_mac         ,   //目的MAC
    output  [31:0]  dst_ip          ,   //目的IP
    output  [15:0]  dst_port        ,   //目的端口

    output  [47:0]  src_mac         ,   //源端MAC
    output  [31:0]  src_ip          ,   //源端IP
    output  [15:0]  src_port            //源端端口
);

parameter   DST_MAC     =   48'hD4_93_90_17_C7_FF;      //接收到arp应答报文之前，给一个错误的mac地址
parameter   DST_IP      =   {8'd192,8'd168,8'd1,8'd200};
parameter   DST_PORT    =   32'd5000;

parameter   SRC_MAC     =   48'h12_34_56_78_9a_bc;      //FPGA的mac地址
parameter   SRC_IP      =   {8'd192,8'd168,8'd1,8'd100};
parameter   SRC_PORT    =   32'd6000;

reg     [47:0]  dst_mac_r;

always@(posedge clk or negedge rst_n)
    if(!rst_n)
        dst_mac_r <= DST_MAC;
    else if(arp_ack)            //接收到arp应答报文，更新目的MAC
        dst_mac_r <= arp_mac;

assign dst_mac  =   dst_mac_r;
assign dst_ip   =   DST_IP;
assign dst_port =   DST_PORT;

assign src_mac  =   SRC_MAC;
assign src_ip   =   SRC_IP;
assign src_port =   SRC_PORT;

endmodule

