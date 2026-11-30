#include <REGX52.H>
#include "Delay.h"
#include "SHUMA.h"
#include "JUZHEN.h"
#include "TIME.h"
#include "KEY.h"

sbit Motor=P1^0;

unsigned char count,compare,keynum,speed=0; 
void main ()
{  Timer0_Init();
	
while(1)
{   shuma(1,speed); 
	keynum=key();
	if(keynum==1)
	{  speed++;
		 speed%=4;
	   if(speed==0)compare=0;
		 if(speed==1)compare=50;
		 if(speed==2)compare=75;
		 if(speed==3)compare=100;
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
		Motor=1;
	else
   Motor=0;		

}