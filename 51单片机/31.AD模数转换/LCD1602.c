#include <REGX52.H>
#include "Delay.h"
#include <math.h>

sbit LCD_RS=P2^6;    //控制读写
sbit LCD_RW=P2^5;    //控制发送数据还是命令
sbit LCD_E=P2^7;     //使能引脚

#define LCD_DatePort P0



void LCD_WriteCommand(unsigned char Command)
{   LCD_RS=0;
	  LCD_RW=0;
	  LCD_DatePort= Command;
	  LCD_E=1;
	  Delay(1);
	  LCD_E=0;
    Delay(1);
}

void  LCD_WriteDate(unsigned char Date)
{
    LCD_RS=1;
	  LCD_RW=0;
	  LCD_DatePort= Date;
	  LCD_E=1;
	  Delay(1);
	  LCD_E=0;
    Delay(1);
}
   void LCD_SetCursor(unsigned char line,unsigned char column)
{if(line==1)
   LCD_WriteCommand(0x80|(column-1));
	else
		LCD_WriteCommand(0x80|(column-1)+0x40);
}

void LCD_Init()
{   LCD_WriteCommand(0x38);
	LCD_WriteCommand(0x0c);
	LCD_WriteCommand(0x06);
	LCD_WriteCommand(0x01);
}

void LCD_ShowChar(unsigned char line,unsigned char column,unsigned char Char)
{   LCD_SetCursor(line,column);
	 LCD_WriteDate(Char) ;
}
void LCD_ShowString(unsigned char line,unsigned char column,unsigned char *String)
{
        unsigned char i;
    LCD_SetCursor(line,column);
	for(i=0;String[i]!='\0';i++)
	{LCD_WriteDate(String[i]);}
}

void LCD_ShowNum(unsigned char line,unsigned char column,unsigned int num,unsigned int length)
{    int i;
	LCD_SetCursor(line,column);
	for(i=length;i>0;i--)
	{
	LCD_WriteDate('0'+num/(int)pow(10,i-1)%10);
	}
}
void LCD_ShowSignedNum(unsigned char line,unsigned char column, int num,unsigned int length)
{    int i; unsigned int number;
	LCD_SetCursor(line,column);
	
	if(num>=0)
	{LCD_WriteDate('+');
	number=num;
	}
	else
	{ LCD_WriteDate('-');
	number=-num;
	}
		
	for(i=length;i>0;i--)
	{
	LCD_WriteDate('0'+number/(int)pow(10,i-1)%10);
	}
}

void LCD_ShowHexNum(unsigned char line,unsigned char column, unsigned char num,unsigned int length)
{   unsigned char i,singlenum;
   LCD_SetCursor(line,column);
	for(i=length;i>0;i--)
	{     singlenum=num/(int)pow(16,i-1)%16;
		if(singlenum<10)
	  LCD_WriteDate('0'+ singlenum);
		else
		LCD_WriteDate('A'+ singlenum-10);	
	}
}	

void LCD_ShowBinNum(unsigned char line,unsigned char column, unsigned char num,unsigned int length)
{      unsigned char i;
   LCD_SetCursor(line,column);
   for(i=length;i>0;i--)
	{
	LCD_WriteDate('0'+num/(int)pow(2,i-1)%2);
	}
}