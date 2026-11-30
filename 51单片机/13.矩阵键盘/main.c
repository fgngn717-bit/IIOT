#include <REGX52.H>
#include "Delay.H"
#include  "LCD1602.H"
#include "juzhen.H"
unsigned int n;
void main ()
{ LCD_Init();
LCD_ShowString(1,1,"juzhen:");			 
while(1)
{
	n=f();
	if(n)
	{
	LCD_ShowNum(2,1,n,2);
	}
	}

}
