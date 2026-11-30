#include <REGX52.H>
#include "DS18B20.h"
#include "JUZHEN.h"
#include "AT24C02.h"
#include "LCD1602.h"
#include "DELAY.h"
#include "KEY.h"
float Tshow,T,TH,TL;
unsigned char keynum;

void main ()
{ TH=AT24C02_ReadByte(0);
	TL=AT24C02_ReadByte(1);
	if(TH>125||TL<-55||TH<=TL)
	{TH=26;TL=16;}
	LCD_Init();
	LCD_ShowString(1,1,"T:");
	LCD_ShowString(2,1,"TH:");
	LCD_ShowString(2,9,"TL:");
while(1)
{ 
	keynum=f();
  DS18B20_ConvertT();
	T=DS18B20_READT();
	
	if(T<0)
	{
	Tshow=-T;
	LCD_ShowChar(1,3,'-');	
	}
	else
	{Tshow=T;LCD_ShowChar(1,3,'+');}
	
	LCD_ShowNum(1,4,Tshow,3);
	LCD_ShowChar(1,7,'.');
	LCD_ShowNum(1,8,(unsigned long)(Tshow*10000)%10000,3);
	if(keynum)
	{
	if(keynum==1)
	{TH++;if(TH>=125)TH=125;}
	if(keynum==2)
	{TH--;   if(TH<=TL)TH++;   }
	if(keynum==3)
	{	TL++; if(TH<=TL)TL--;    }
	if(keynum==4)
	{	TL--;if(TL<-55)TL=-55; }
	}
	LCD_ShowSignedNum(2,4,TH,3);
	LCD_ShowSignedNum(2,12,TL,3);
	AT24C02_WriteByte (0,TH);
	Delay(5);
	AT24C02_WriteByte (1,TL);
	Delay(5);
	if(T>TH)
		{LCD_ShowString(1,13,"OV:H" );       }
		else if(T<TL)
		{LCD_ShowString(1,13,"OV:L" );       }
else 	
{LCD_ShowString(1,13,"    " );       }	
}
}
