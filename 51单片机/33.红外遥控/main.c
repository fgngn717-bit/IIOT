#include <REGX52.H>
#include "Delay.h"
#include "LCD1602.h"
#include "Int0.h"
#include "TIME.h"
#include "IR.h"

unsigned char Address,Num;
 
unsigned char Command;
void main()
{ 
	LCD_Init();
	LCD_ShowString(1,1,"ADDR CMD  NUM");
	LCD_ShowString(2,1,"00   000  000");
	IR_Init();
	
  
while (1) {
    if (IR_GetDateFlag()||IR_GetRepeatFlag()) {
        Address = IR_GetAddress();
        Command = IR_GetCommand();
        LCD_ShowHexNum(2, 1, Address, 2);
        LCD_ShowHexNum(2, 7, Command, 3);
    } 
		if(Command==0x15)
		{
		Num--;
		}
		if(Command==0x09)
		{
		Num++;
		}
		 LCD_ShowNum(2, 11, Num, 3);
}
}



