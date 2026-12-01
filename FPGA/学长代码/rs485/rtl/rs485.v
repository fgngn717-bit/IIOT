module rs485
(
    input    wire             sys_clk       ,
    input    wire             sys_rst_n     ,
    input    wire             key_in_w      ,
    input    wire             key_in_b      ,
    input    wire             rx            ,

    output    wire            tx            ,
    output    wire            re            ,
    output    wire   [3:0]    led           
);


wire             w_flag;
wire             b_flag;
wire    [3:0]    w_led ;
wire             b_led ;
wire     [7:0]   rx_data;
wire     [7:0]   po_data;
wire             po_flag;


breath_led    breath_led_inst
(
    .sys_clk     (sys_clk  ),
    .sys_rst_n   (sys_rst_n),

    .led_out     (b_led)
);

uart_rx   uart_rx_inst
(
    .sys_clk     (sys_clk  ),
    .sys_rst_n   (sys_rst_n),
    .rx          (rx       ),

    .po_data     (rx_data  ),
    .po_flag     ( )
);

uart_tx   uart_tx_inst
(
    .sys_clk       (sys_clk  ) ,
    .sys_rst_n     (sys_rst_n) ,
    .pi_data       (po_data  ) ,
    .pi_flag       (po_flag  ) ,

    .work_en       (re       ) ,
    .tx            (tx       )
);

endmodule