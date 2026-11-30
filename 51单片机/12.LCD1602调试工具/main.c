
#include <REGX52.H>
#include "LCD1602.H"
#include "DELAY.H"

void main ()
{int result=0;
	while(1)
	{LCD_Init ();
		result++;
LCD_ShowNum(1,1,result,3);
		Delay(100);
	
	}
	
	
}

