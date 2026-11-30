#include <REGX52.H>
#include "DELAY.h"
#include "LCD1602.h"
#include  "AT24C02.h"
#include  "JUZHEN.H "
#include "KEY.h"
unsigned char keynum ;
unsigned int num;
void main ()
{ 

LCD_Init(); 
LCD_ShowNum(2,1,num,4);
while(1)            
{   keynum=f(); 	
	if(keynum==1)
	{num++;
	LCD_ShowNum(2,1,num,4);  }
		if(keynum==2)
	{num--;
	LCD_ShowNum(2,1,num,4);  }
		if(keynum==3)
	{  AT24C02_WriteByte(0,num%256);
		Delay(5);
		 AT24C02_WriteByte(1,num/256);
		Delay(5);
	LCD_ShowString(2,8,"write ok");
		Delay(100);
		LCD_ShowString(2,8,"        ");  }
		if(keynum==4)
	{ num=AT24C02_ReadByte(0);
		num|=AT24C02_ReadByte(1)<<8;
	  LCD_ShowNum(2,1,num,4);
		LCD_ShowString(2,8,"read ok");
		Delay(100);
		LCD_ShowString(2,8,"        "); 
	}
 
}

}