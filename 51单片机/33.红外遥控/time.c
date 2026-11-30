#include <REGX52.H>



			
	void Timer0_Init() {
    TMOD &= 0xF0;
    TMOD |= 0x01;
    TL0 = 0;
    TH0 = 0;
    TF0 = 0;
    TR0 = 0;
//    ET0 = 1;  // 启用定时器 0 中断
//    EA = 1;   // 启用全局中断
//    PT0 = 1; 
}		


void Timer0_setcounter(unsigned int value)
{
  TH0=value/256;
	TL0=value%256;

}

unsigned int Timer0_getcounter()
{
return (TH0<<8)|TL0;
}

void Timer0_Run(unsigned char Flag)
{
    TR0=Flag;
}	
