module simple_fsm
(
    input   wire    sys_clk,
    input   wire    sys_rst_n,
    input   wire    pi_money,//是否输出一块钱

    output   reg    po_cloa//是否输出
);
//独热码
parameter    IDIE   = 3'b001;
parameter    ONE   = 3'b010;
parameter    TWO   = 3'b100;

reg    [2:0]   state;
//一进制
always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n == 1'b0)
     state  <=  IDIE;
     else  case(state)
    IDIE:
    if(pi_money == 1'b1)
    state  <=  ONE;
    else
    state  <=  IDIE;
    ONE:
    if(pi_money == 1'b1)
    state  <=  TWO;
    else
    state  <=  ONE;
    TWO:
    if(pi_money == 1'b1)
    state  <=  IDIE;
    else
    state  <=  TWO;
    default:
    state  <=  IDIE;  
     endcase
//是否输出 1为输出，0为不输出
always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n == 1'b0)
     po_cloa <= 1'b0;
    else  if((state  ==  TWO)&&(pi_money == 1'b1))
     po_cloa <= 1'b1;
     else
     po_cloa <= 1'b0;

endmodule


