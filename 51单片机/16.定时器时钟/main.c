#include "LCD1602.h"
#include <REGX52.H>
#include "TIME.h"
unsigned char hour=0,min=0,sec=0;
void main ()
{      
    	LCD_Init();
		LCD_ShowString(1,1,"clock:");     
     	Timer0_Init();
while(1)
{
             LCD_ShowNum(2,1,hour,2);
			 LCD_ShowString(2,3,":");
             LCD_ShowNum(2,4,min,2);
	         LCD_ShowString(2,6,":");
	         LCD_ShowNum(2,7,sec,2);
}

}
unsigned int count;   
void Timer0_Routine() interrupt 1
{
  TL0 = 0x18;				
	TH0 = 0xFC;	
	count++;    
	if(count>=1000)
	{count=0;
		   sec++;
if(sec>=60)		
{sec=0;min++;
  if(min>=60)
	{min=0;hour++;
	  if(hour>=24)
	hour=0;}  }
}
	}                        

