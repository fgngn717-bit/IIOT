#include <REGX52.H>
#include "LCD1602.h"
#include "DS1302.h"
void main ()
{      
	     LCD_Init();
//	     DS1302_Init();	    


//	     DS1302_settime();
while(1)
{   
	LCD_ShowString(1,1,"Helloworld!");
//	DS1302_readtime();  
//  LCD_ShowNum(1,1,TIME[0],2);
//	
//	LCD_ShowString(1,3,"-");
//	LCD_ShowNum(1,4,TIME[1],2);
//	LCD_ShowString(1,6,"-");
//	LCD_ShowNum(1,7,TIME[2],2);
//	LCD_ShowString(1,9,"             ");
//	LCD_ShowNum(2,1,TIME[3],2);
//	LCD_ShowString(2,3,":");
//	LCD_ShowNum(2,4,TIME[4],2);
//	LCD_ShowString(2,6,":");
//	LCD_ShowNum(2,7,TIME[5],2);
//	LCD_ShowString(2,9,"             ");
//	

}
  }

