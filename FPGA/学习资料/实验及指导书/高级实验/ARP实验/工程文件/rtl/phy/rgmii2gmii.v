/**************************************************************
@File    :   rgmii2gmii.v
@Time    :   2023/04/27 18:43:19
@Author  :   WangHaodong 
@EditTool:   VS Code 
@Font    :   UTF-8 
@Function:    
**************************************************************/
module rgmii2gmii(
    output              gmii_rx_clk     , //GMII 发送时钟
    output      [7:0]   gmii_rxd        , //GMII 发送数据
    output              gmii_rx_en      , //GMII 发送数据使能信号
    output              gmii_rx_err     ,

    input               rgmii_rxclk     , //RGMII 发送时钟 
    input  	    	    rgmii_rx_ctl    , //RGMII 发送数据控制信号
    input       [3:0]   rgmii_rxd         //RGMII 发送数据
);

ddio_in_x4	ddio_in_x4_inst (
	.datain         ( rgmii_rxd     ),
	.inclock        ( rgmii_rxclk   ),
	.dataout_h      ( gmii_rxd[3:0]	),
	.dataout_l      ( gmii_rxd[7:4]	)
	);

ddio_in_x1	ddio_in_x1_inst (
	.datain         ( rgmii_rx_ctl  ),
	.inclock        ( rgmii_rxclk   ),
	.dataout_h      ( gmii_rx_en    ),
	.dataout_l      ( gmii_rx_err   )
	);

assign gmii_rx_clk = rgmii_rxclk;

endmodule

