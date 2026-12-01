module complex_fsm
(
    input   wire    sys_clk,
    input   wire    sys_rst_n,
    input   wire    pi_money_half,
    input   wire    pi_money_one,

    output   reg    po_cloa,
    output   reg    po_money
);
//独热码
parameter    IDIE        = 5'b00001;
parameter    Half        = 5'b00010;
parameter    ONE         = 5'b00100;
parameter    ONE_Half    = 5'b01000;
parameter    TWO         = 5'b10000;

reg    [4:0]   state;
wire    [1:0]   pi_money;

assign   pi_money = {pi_money_one,pi_money_half};

//一进制
always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n == 1'b0)
     state  <=  IDIE;
     else  case(state)
    IDIE:
    if(pi_money == 2'b01)
    state  <=  Half;
    else    if(pi_money == 2'b10)
    state  <=  ONE;
    else
    state  <=  IDIE;
    Half:
    if(pi_money == 2'b01)
    state  <=  ONE;
    else    if(pi_money == 2'b10)
    state  <=  ONE_Half;
    else
    state  <=  Half;
    ONE:
    if(pi_money == 2'b01)
    state  <=  ONE_Half;
    else    if(pi_money == 2'b10)
    state  <=  TWO;
    else
    state  <=  ONE;
    ONE_Half:
    if(pi_money == 2'b01)
    state  <=  TWO;
    else    if(pi_money == 2'b10)
    state  <=  IDIE;
    else
    state  <=  ONE_Half;
    TWO:
    if(pi_money == 2'b01)
    state  <=  IDIE;
    else    if(pi_money == 2'b10)
    state  <=  IDIE;
    else
    state  <=  TWO;
    default: state <= IDIE;
    endcase
//是否输出 1为输出，0为不输出
always@(posedge sys_clk or negedge sys_rst_n)
     if(sys_rst_n == 1'b0)
     po_cloa <= 1'b0;
    else  if((state == TWO && pi_money == 2'b01)||(state == TWO && pi_money == 2'b10)||(state == ONE_Half && pi_money == 2'b10))
     po_cloa <= 1'b1;
     else
     po_cloa <= 1'b0;
    
    always@(posedge sys_clk or negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
    po_money <= 1'b0;
   else  if((state == TWO) && (pi_money == 2'b10))
   po_money <= 1'b1;
    else
   po_money <= 1'b0;
endmodule


