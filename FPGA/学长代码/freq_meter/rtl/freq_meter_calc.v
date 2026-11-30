module freq_meter_calc
(
    input    wire              sys_clk     ,
    input    wire              sys_rst_n   ,
    input    wire              clk_test    ,//待测时钟信号

    output   reg    [31:0]     freq         //计算频率
);

parameter    cnt_gate_s_max  =  27'd74_999_999;//1.5s  50MHZ
parameter    cnt_rise_max    =  27'd12_499_999;//0.25s
parameter    cnt_stand_freq  =  27'd100_000_000;//100MHZ


reg     [26:0]       cnt_gate_s       ;//软件闸门计数器
reg                  gate_s           ;//软件闸门
reg                  gate_a           ;//实际闸门
reg     [47:0]       cnt_clk_test     ;//待测时钟信号
reg                  gate_a_test  ;//寄存器
reg     [47:0]       cnt_clk_test_reg ;//待测时钟信号时期周期数
reg     [47:0]       cnt_clk_stand    ;//标准时钟信号
reg                  gate_a_stand ;//寄存器
reg     [47:0]       cnt_clk_stand_reg;//标准时钟信号时期周期数
reg                  calc_flag        ;//计算信号
reg     [63:0]       freq_reg         ;
reg                  calc_flag_reg    ;

wire            clk_stand           ;   //标准时钟,频率100MHz
wire            gate_a_fall_s       ;   //实际闸门下降沿(标准时钟下)
wire            gate_a_fall_t       ;   //实际闸门下降沿(待检测时钟下)

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_gate_s  <=  27'd0;
    else    if(cnt_gate_s == cnt_gate_s_max)
        cnt_gate_s  <=  27'd0;
    else
        cnt_gate_s  <=  cnt_gate_s + 27'd1;

always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        gate_s  <=  1'b0;
    else    if((cnt_gate_s>= cnt_rise_max)
                && (cnt_gate_s <= (cnt_gate_s_max - cnt_rise_max)))
        gate_s  <=  1'b1;
    else
        gate_s  <=  1'b0;

//gate_a:实际闸门
always@(posedge clk_test or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        gate_a  <=  1'b0;
    else
        gate_a  <=  gate_s;

//cnt_clk_stand:标准时钟周期计数器,计数实际闸门下标准时钟周期数
always@(posedge clk_stand or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_clk_stand   <=  48'd0;
    else    if(gate_a == 1'b0)
        cnt_clk_stand   <=  48'd0;
    else    if(gate_a == 1'b1)
        cnt_clk_stand   <=  cnt_clk_stand + 1'b1;

//cnt_clk_test:待检测时钟周期计数器,计数实际闸门下待检测时钟周期数
always@(posedge clk_test or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_clk_test    <=  48'd0;
    else    if(gate_a == 1'b0)
        cnt_clk_test    <=  48'd0;
    else    if(gate_a == 1'b1)
        cnt_clk_test    <=  cnt_clk_test + 1'b1;

//gate_a_stand:实际闸门打一拍(标准时钟下)
always@(posedge clk_stand or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        gate_a_stand    <=  1'b0;
    else
        gate_a_stand    <=  gate_a;

//gate_a_fall_s:实际闸门下降沿(标准时钟下)
assign  gate_a_fall_s = ((gate_a_stand == 1'b1) && (gate_a == 1'b0))
                        ? 1'b1 : 1'b0;

//cnt_clk_stand_reg:实际闸门下标志时钟周期数
always@(posedge clk_stand or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_clk_stand_reg   <=  32'd0;
    else    if(gate_a_fall_s == 1'b1)
        cnt_clk_stand_reg   <=  cnt_clk_stand;

//gate_a_test:实际闸门打一拍(待检测时钟下)
always@(posedge clk_test or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        gate_a_test <=  1'b0;
    else
        gate_a_test <=  gate_a;

//gate_a_fall_t:实际闸门下降沿(待检测时钟下)
assign  gate_a_fall_t = ((gate_a_test == 1'b1) && (gate_a == 1'b0))
                        ? 1'b1 : 1'b0;

//cnt_clk_test_reg:实际闸门下待检测时钟周期数
always@(posedge clk_test or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_clk_test_reg   <=  32'd0;
    else    if(gate_a_fall_t == 1'b1)
        cnt_clk_test_reg   <=  cnt_clk_test;

//calc_flag:待检测时钟时钟频率计算标志信号
always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        calc_flag   <=  1'b0;
    else    if(cnt_gate_s == (cnt_gate_s_max - 1'b1))
        calc_flag   <=  1'b1;
    else
        calc_flag   <=  1'b0;

//freq_reg:待检测时钟信号时钟频率寄存
always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        freq_reg    <=  64'd0;
    else    if(calc_flag == 1'b1)
        freq_reg    <=  (cnt_stand_freq * cnt_clk_test_reg / cnt_clk_stand_reg);

//calc_flag_reg:待检测时钟频率输出标志信号
always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        calc_flag_reg   <=  1'b0;
    else
        calc_flag_reg   <=  calc_flag;

always@(posedge sys_clk or negedge sys_rst_n)//系统时钟
    if(sys_rst_n  ==  1'b0)
    freq  <=  32'd0;
    else    if(calc_flag  ==  1'b1)
    freq   <=  freq_reg[31:0];


clk_stand   clk_stand_inst 
(
    .areset   ( ~sys_rst_n ),
     .inclk0  ( sys_clk    ),
     .c0      ( clk_stand  )
);

endmodule