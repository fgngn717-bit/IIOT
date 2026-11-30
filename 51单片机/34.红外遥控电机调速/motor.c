#include <REGX52.H>
 #include "TIME1.h"
sbit Motor=P1^0;
unsigned char Counter,Compare;
void Motor_Init()
{
Timer1_Init();
}
void Motor_SetSpeed(unsigned char Speed)
{
 Compare=Speed;

}

void Timer1_Routine() interrupt 3
{  unsigned char count;
  TL0 = 0x9C;				
	TH0 = 0xFF;				
	count++;
	count%=100;
	if(count<Compare)
		Motor=1;
	else
   Motor=0;		

}