#include <REGX52.H>

void Timer0_Init()
{
	TMOD &= 0xF0;			//设置定时器模式
	TMOD |= 0x01;			//设置定时器模式
	TL0 = 0x18;				//设置定时初始值
	TH0 = 0xFC;				//设置定时初始值
	TF0 = 0;				//清除TF0标志
	TR0 = 1;	//定时器0开始计时
	
	TH0=64535/256;
	TL0=64535%256;
	 
	ET0=1;
	EA=1;
	PT0=0;
}
/*定时器中断函数模板
void Timer0_Fun() interrupt 1
{
static unsigned int Num;
	TL0 = 0x18;				//设置定时初始值
	TH0 = 0xFC;		
	Num++;

if(Num>=1000)
{
Num=0; 

}
}*/
