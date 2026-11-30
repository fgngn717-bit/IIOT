#include <REGX52.H>
#include "Delay.h"

sbit RCK=P3^5;    //存储寄存器时钟
sbit SCK=P3^6;     //移位寄存器时钟
sbit SER=P3^4;    //串行数据输入  
void MatrixLED_Init()     //点阵屏初始化
{
 SCK=0;  RCK=0;

}



void _74HC595_WriteByte(unsigned char byte)
{
     unsigned char i;
	for(i=0;i<8;i++)
	{
	    SER=byte&(0x80>>i);
		  SCK=1;
		  SCK=0;
	
	}
	RCK=1;
	RCK=0;

}


void MatrixLED_Showcolumn(unsigned char column,date)
{
          _74HC595_WriteByte(date);
	        P0=~(0x80>>column);
          Delay(0.9);
        	P0=0xff;
	

}
