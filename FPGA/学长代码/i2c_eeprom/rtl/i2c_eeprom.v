module i2c_eeprom
(
    input     wire     sys_clk   ,
    input     wire     sys_rst_n ,
    input     wire     key_wr    ,
    input     wire     key_rd    ,

    output    wire     ds        ,
    output    wire     oe        ,
    output    wire     shcp      ,
    output    wire     stcp      ,
    output    wire     i2c_scl   ,
    output    wire     i2c_sda   
);
 
wire          read     ;
wire          write    ;
wire          i2c_start; 
wire          wr_en    ; 
wire  [15:0]  byte_addr; 
wire  [7:0]   wr_data  ; 
wire          rd_en    ; 
wire  [7:0]   fifo_data; 
wire  [7:0]   rd_data  ; 
wire          i2c_end  ; 
wire          i2c_clk  ; 
   
key_filter     key_filter_inst_write
(
     .sys_clk      (sys_clk  ),
     .sys_rst_n    (sys_rst_n),
     .key_in       (key_wr   ),

     .key_flag     (write )
); 

key_filter     key_filter_inst_read
(
     .sys_clk      (sys_clk  ),
     .sys_rst_n    (sys_rst_n),
     .key_in       (key_rd   ),

     .key_flag     (read )
);
i2c_rw_data    i2c_rw_data_inst
(
    .sys_clk       (sys_clk  ),
    .sys_rst_n     (sys_rst_n),
    .write         (write),
    .read          (read ),
    .rd_data       (rd_data),
    .i2c_end       (i2c_end),
    .i2c_clk       (i2c_clk),
             
    .i2c_start     (i2c_start),
    .wr_en         (wr_en    ),
    .byte_addr     (byte_addr),  
    .wr_data       (wr_data  ),
    .rd_en         (rd_en    ),
    .fifo_data     (fifo_data)       
);
i2c_ctrl    i2c_ctrl_inst
(
    .sys_clk     (sys_clk  ),
    .sys_rst_n   (sys_rst_n),
    .i2c_start   (i2c_start),
    .wr_en       (wr_en    ),
    .byte_addr   (byte_addr),
    .wr_data     (wr_data  ),
    .rd_en       (rd_en    ),
    .addr_num    (1'b1 ),

    .i2c_scl     (i2c_scl),
    .i2c_sda     (i2c_sda),
    .rd_data     (rd_data),
    .i2c_end     (i2c_end),    
    .i2c_clk     (i2c_clk)
);   
seg_595_dynamic    seg_595_dynamic_inst
(
    .sys_clk     (sys_clk  ),
    .sys_rst_n   (sys_rst_n),
    .data        (fifo_data ),
    .point       (         ),
    .seg_en      (         ),
    .sign        (1'b1 ),

    .ds          (ds  ),
    .shcp        (shcp),
    .stcp        (stcp),  
    .oe          (oe  ) 
);
 

 


endmodule