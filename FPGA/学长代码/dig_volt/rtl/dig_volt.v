module dig_volt
(
    input	 wire	          sys_clk    ,
    input	 wire	          sys_rst_n  ,
    input    wire  [7:0]      ad_data    ,//AD输入数据

    output    wire            ad_clk     ,    
    output    wire            ds       ,
    output    wire            shcp     ,
    output    wire            stcp     ,
    output    wire            oe        
);

wire    [15:0]   volt;   
wire             sign;

adc     adc_inst
(
    .sys_clk          (sys_clk  ),
    .sys_rst_n        (sys_rst_n),
    .ad_data          (ad_data  ),//AD输入数据

    . ad_clk          ( ad_clk  ) ,    //AD驱动时钟信号，最大支持20MHZ
    . volt            ( volt    ) ,      //转换后的电压值
    . sign            ( sign    ) //正负号
);
  
seg_595_dynamic    seg_595_dynamic_inst
(
    .sys_clk         (sys_clk  ),
    .sys_rst_n       (sys_rst_n),
    .data            (volt     ),
    .point           (6'b001_000),
    .seg_en          ( 1'b1  ),
    .sign            ( sign  ),
                      
    .ds              (ds       ),
    .shcp            (shcp     ),
    .stcp            (stcp     ),
    .oe              (oe       ) 
);



endmodule