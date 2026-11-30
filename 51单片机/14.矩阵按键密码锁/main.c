#include <REGX52.H>
#include "Delay.H"
#include  "LCD1602.H"
#include "juzhen.H"
unsigned int n,password,count=0;
void main ()
	{ LCD_Init();
		LCD_ShowString(1,1,"password:");
		
		 
while(1)
{
	n=f();
	if(n)
	{
	if(n<=10)
	{if(count<=4){password=password*10;
	password=n%10+password;}
		LCD_ShowNum(2,1,password,4);
		
	}
	if(n==11)
	{
	if(password==1234)
	{
	LCD_ShowString(1,12,"ok ");
		password=0;+
	count=0;
		LCD_ShowNum(2,1,password,4);
	}
	else
	{
	LCD_ShowString(1,12,"err");
		password=0;
	count=0;
		LCD_ShowNum(2,1,password,4);
	}
	}
	if(n==12)
	{
	password=0;LCD_ShowNum(2,1,password,4);
	}
	
	}
	}

}
