#include <REGX52.H>
#include "Delay.h"
#include "LCD1602.h"
#include "XPT2046.h"


void main ()
{     unsigned int AD=0;LCD_Init();
	   LCD_ShowString(1,1,"ADJ NTC RG");
while(1)
{
    AD= XPT2046_ReadAD(XPT2046_XP8);
	  LCD_ShowNum(2,1,AD,3);
	  AD= XPT2046_ReadAD(XPT2046_YP8);
	LCD_ShowNum(2,5,AD,3);
	  AD= XPT2046_ReadAD(XPT2046_VBAT8);
	LCD_ShowNum(2,9,AD,3);
	
	  Delay(10);
}
}