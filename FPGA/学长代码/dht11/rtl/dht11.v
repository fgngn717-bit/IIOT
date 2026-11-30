module dht11
(
    input    wire     sys_clk     ,
    input    wire     sys_rst_n   ,
    input    wire     key         ,
    inout    wire     dht11       ,

    output   wire     ds          ,
    output   wire     shcp        ,
    output   wire     stcp        ,  
    output   wire     oe         
);

wire            key_flag   ;
wire   [19:0]   data_out   ;      
wire            sign       ;   

key_filter    key_filter_inst
(
     .sys_clk    (sys_clk  ),
     .sys_rst_n  (sys_rst_n),
     .key_in     (key   ),

     .key_flag   (key_flag )
);

dht11_ctrl   dht11_ctrl_inst
(
    .sys_clk     (sys_clk  ),
    .sys_rst_n   (sys_rst_n),
    .key_flag    (key_flag ),
    .dht11       (dht11    ),//信号

    .data_out    (data_out ),
    .sign        (sign     )
);

seg_595_dynamic    seg_595_dynamic_inst
(
    .sys_clk      (sys_clk  ),
    .sys_rst_n    (sys_rst_n),
    .data         (data     ),
    .point        (6'b000_010    ),
    .seg_en       (1'b1   ),
    .sign         (sign     ),

    .ds           (ds       ),
    .shcp         (shcp     ),
    .stcp         (stcp     ),  
    .oe           (oe       ) 
);

endmodule