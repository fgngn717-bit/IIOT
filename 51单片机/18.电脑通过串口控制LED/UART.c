#include <REGX52.H>

void UART_Init()  //对相关寄存器的配置，完成了串口通信的初始化工作，
{
	

	PCON |= 0x80;		//使能波特率倍速位SMOD
	SCON = 0x50;		//8位数据,可变波特率
	TMOD &= 0x0F;		//设置定时器模式
	TMOD |= 0x20;		//设置定时器模式
	TL1 = 0xF4;			//设置定时初始值
	TH1 = 0xF4;			//设置定时重载值
	ET1 = 0;			//禁止定时器中断
	TR1 = 1;			//定时器1开始计时
  EA=1;
	ES=1;
}

void shuchu(unsigned char byte) //输出byte的数字
	

{
  SBUF=byte;
	while(TI==0); //TI为发送中断标志位
	TI=0;


}


//void UART_Routine () interrupt 4  //输出串口模板   
//{
//if(RI==1)
//{	P2=~SBUF;
//RI=0;    }

//}