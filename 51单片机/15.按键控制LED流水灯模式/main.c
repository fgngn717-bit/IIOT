#include <REGX52.H>
#include "KEY.h"
#include "TIME.h"
#include "INTRINS.h"


                  
unsigned char key;  
unsigned char LEDnum; 
	void main ()
	{        P2=0xFE;   Timer0_Init() ;  //定时1ms产生一次中断
		            
	while(1)
	{              
		 key= num();
	      	if(key)       
	{      
	         if(key==1)
			{   LEDnum++;
				if(LEDnum>=2)
			{LEDnum=0;}
			}
				}
				 }
	}
	
	

unsigned int count;
void Timer0_Routine() interrupt 1
{
  TL0 = 0x18;				
	TH0 = 0xFC;	
	count++;    
	if(count>=500)
	{count=0;
	 if(LEDnum==0)
	  P2=_crol_(P2,1);
	 if(LEDnum==1)
	  P2=_cror_(P2,1);
	}                        

}
