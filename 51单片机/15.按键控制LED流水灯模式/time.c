#include <REGX52.H>

void Timer0_Init(void)        //1毫秒@12.000MHz
{
    TMOD &= 0xF0;            //设置定时器模式,前四位不动，后四位置零
    TMOD |= 0x01;            //设置定时器模式，前四位不动，第四位置一
    TL0 = 0x18;                //设置定时初始值，65535/256
    TH0 = 0xFC;                //设置定时初始值，65535%256
    TF0 = 0;                //清除TF0标志
    TR0 = 1;                //定时器0开始计时
    ET0=1;                  //中断打开
    EA=1;                   //中断打开
    PT0=0;                  //默认低优先级
}
//unsigned int count;   定时函数
//void Timer0_Routine() interrupt 1
//{
//  TL0 = 0x18;				
//	TH0 = 0xFC;	
//	count++;    
//	if(count>=500)
//	{count=0;
//		        if(LEDnum==0)
//							  P2=_crol_(P2,1);
//						  if(LEDnum==1)
//							P2=_cror_(P2,1);
//	}                        

//}