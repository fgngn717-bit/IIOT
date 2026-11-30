// time.c
#include <REGX52.H>

void Timer0_Init() {
    TMOD &= 0xF0;
    TMOD |= 0x01;
    TL0 = 0x18;
    TH0 = 0xFC;
    TF0 = 0;
    TR0 = 1;
    EA = 1;
    ET0 = 1;
    PT0 = 0;
}
//unsigned int count;   定时函数
//void Timer0_Routine() interrupt 1
//{
//  TL0 = 0x18;				
//	TH0 = 0xFC;	//一毫秒溢出一次
//	count++;    
//	if(count>=500)
//	{count=0;
//		        if(LEDnum==0)
//							  P2=_crol_(P2,1);
//						  if(LEDnum==1)
//							P2=_cror_(P2,1);
//	}                        

//}

