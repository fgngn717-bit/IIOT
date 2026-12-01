/**************************************************************
@File    :   gmii2rgmii.v
@Time    :   2023/03/29 14:43:00
@Author  :   WangHaodong 
@Function:    
**************************************************************/

module gmii2rgmii(
    input           gmii_tx_clk     , //GMII 发送时钟
    input           gmii_tx_en      , //GMII 发送数据使能信号
    input   [7:0]   gmii_txd        , //GMII 发送数据

    output          rgmii_txc       , //RGMII 发送时钟 
    output  		rgmii_tx_ctl    , //RGMII 发送数据控制信号
    output  [3:0]   rgmii_txd         //RGMII 发送数据
);

assign rgmii_txc = gmii_tx_clk;

ddio_out_x1	ddio_out_x1_inst (
	.datain_h 	( gmii_tx_en 		),
	.datain_l 	( gmii_tx_en ^ 0 	),
	.outclock 	( gmii_tx_clk 		),
	.dataout 	( rgmii_tx_ctl 		)
	);

ddio_out_x4	ddio_out_x4_inst (
	.datain_h 	( gmii_txd[3:0] 	),
	.datain_l 	( gmii_txd[7:4] 	),
	.outclock 	( gmii_tx_clk 		),
	.dataout 	( rgmii_txd 		)
	);

endmodule
