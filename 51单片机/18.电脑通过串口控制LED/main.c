#include <REGX52.H>
#include "UART.h"
void main ()
{   UART_Init();
	
while(1)
{


}

}

void UART_Routine () interrupt 4     
{
	if(RI==1) //RI为接收中断请求标志位
{	P2=~SBUF;
	shuchu(SBUF);
RI=0;    }

}