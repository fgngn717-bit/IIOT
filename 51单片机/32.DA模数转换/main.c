#include "Delay.h"
#include "SHUMA.h"
#include <REGX52.H>
#include "TIME.h"
#include "KEY.h"

sbit DA=P2^1;

unsigned char count,compare,i; 
void main ()
{ 
	Timer0_Init();
	
while(1)
{  
	 for(i=0;i<100;i++)
	{
	 compare=i;
		Delay(10);
	}
	for(i=100;i>0;i--)
	{
  	compare=i;
		Delay(10);
	}
       
}
}

 
void Timer0_Routine() interrupt 1
{
  TL0 = 0x9C;				
	TH0 = 0xFF;				
	count++;
	count%=100;
	if(count<compare)
		DA=1;
	else
    DA=0;		

}