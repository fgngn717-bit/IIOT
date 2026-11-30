#include <REGX52.H>
#include <INTRINS.h>
 void Delay500us()	//@12.000MHz
{
	unsigned char data i;

	_nop_();
	i = 247;
	while (--i);
}
 
sbit Buzzer=P2^5;

void Buzzer_Time(unsigned int x)
{     unsigned char i;
for(i=0;i<x*2;i++)
{
Buzzer=!Buzzer;
 Delay500us();
	}   
}