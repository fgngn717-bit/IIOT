/**************************************************************
@File    :   check_sum.v
@Time    :   2023/04/08 10:12:37
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   GB2312 
@Function:   计算的校验和
**************************************************************/
module check_sum(
    input           clk         ,
    input           rst_n       ,

    input   [3:0]   ip_ver          ,   //IP版本
    input   [3:0]   ip_head_led     ,   //IP首部长度
    input   [7:0]   ip_server       ,   //服务类型
    input   [15:0]  ip_sum_len      ,   //总长度
    input   [15:0]  ip_log          ,   //分段标识
    input   [2:0]   ip_label        ,   //标记
    input   [12:0]  ip_offset       ,   //分段偏移
    input   [7:0]   ip_life_time    ,   //生存时间
    input   [7:0]   ip_protocol     ,   //协议类型
    input   [31:0]  src_ip          ,   //源端IP
    input   [31:0]  dst_ip          ,   //目的IP

    output  [15:0]  ip_check_sum
);

/**************************************************************
                        流水线操作
**************************************************************/
//一级流水线，计算5个32bit的和
reg     [16:0]  sum_r11;     //考虑极端境况，每两个字节都是16'hFFFF，32bit的和最大65535*2=131070，只需要17bit的位宽即可
reg     [16:0]  sum_r12;
reg     [16:0]  sum_r13;
reg     [16:0]  sum_r14;
reg     [16:0]  sum_r15;

always@(posedge clk or negedge rst_n)
    if(!rst_n) begin
        sum_r11 <= 'd0;
        sum_r12 <= 'd0;
        sum_r13 <= 'd0;
        sum_r14 <= 'd0;
        sum_r15 <= 'd0;
    end 
    else begin
        sum_r11 <= {ip_ver,ip_head_led,ip_server} + ip_sum_len[15:0];
        sum_r12 <= ip_log[15:0] + {ip_label,ip_offset[12:0]};
        sum_r13 <= {ip_life_time,ip_protocol} + 16'd0;   //计算时，认为校验和的两个字节为0
        sum_r14 <= src_ip[31:16] + src_ip[15:0];
        sum_r15 <= dst_ip[31:16] + dst_ip[15:0];
    end

//二级流水线，计算5个结果的和
reg     [18:0]  sum_r21;    //3个和的最大值是131070*3，19位即可
reg     [17:0]  sum_r22;    //2个和的最大值是131070*2，18位即可

always@(posedge clk or negedge rst_n)
    if(!rst_n) begin
        sum_r21 <= 'd0;
        sum_r22 <= 'd0;
    end
    else begin
        sum_r21 <= sum_r11 + sum_r12 + sum_r13;
        sum_r22 <= sum_r14 + sum_r15;
    end

//三级流水线，计算出最终的和
reg     [19:0]  sum_r31;    //最大值为131070*5，20位即可

always@(posedge clk or negedge rst_n)
    if(!rst_n)
        sum_r31 <= 'd0;
    else
        sum_r31 <= sum_r21 + sum_r22;

/**************************************************************
                        判断高位数据
**************************************************************/
reg     [19:0]  sum;
always@(posedge clk or negedge rst_n)
    if(!rst_n)
        sum <= 'd0;
    else if(sum_r31[19:16] > 0)
        sum <= sum_r31[19:16] + sum_r31[15:0];
    else if(sum[19:16] > 0)
        sum <= sum[19:16] + sum[15:0];

/**************************************************************
                    输出最终的校验和
**************************************************************/
    assign ip_check_sum = ~sum[15:0];

endmodule
