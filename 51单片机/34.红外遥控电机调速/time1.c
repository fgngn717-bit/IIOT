// time.c
#include <REGX52.H>

void Timer1_Init() {
    TMOD &= 0x0F;
    TMOD |= 0x10;
   TL1 = 0x9C;				//设置定时初始值
	TH1= 0xFF;				//设置定时初始值
    TF1 = 0;
    TR1 = 1;
    EA = 1;
    ET1 = 1;
    PT1 = 0;
}
//unsigned int count;   定时函数
//void Timer1_Routine() interrupt 3
//{
//  TL1 = 0x9C;				
//	TH1 = 0xFF;				
	//一毫秒溢出一次
//	count++;    
//	if(count>=500)
//	{count=0;
//		        if(LEDnum==0)
//							  P2=_crol_(P2,1);
//						  if(LEDnum==1)
//							P2=_cror_(P2,1);
//	}                        

//}

