#include <REGX52.H>

void UART_Init()  //对相关寄存器的配置，完成了串口通信的初始化工作，
{
	TMOD |= 0x20;  // 设置定时器 1 为模式 2
    TH1 = 0xFD;    // 波特率 9600，晶振 11.0592MHz
    TL1 = 0xFD;
    TR1 = 1;       // 启动定时器 1
    SM0 = 0;
    SM1 = 1;       // 设置串口为模式 1
    REN = 1;       // 允许接收
    ES = 1;        // 使能串口中断
    EA = 1;        // 使能总中断
    PS = 1;
}

void shuchu(unsigned char byte) //输出byte的数字
{
  SBUF=byte;
	while(TI==0);
	TI=0;


}