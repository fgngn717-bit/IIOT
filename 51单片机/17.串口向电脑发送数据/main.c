#include <REGX52.H>
#include "Delay.h"
#include "UART.h"

unsigned char s; 
void main  ()
{    UART_Init() ;
	
 while(1)
 {
    shuchu(s);
	s++;
	Delay(50);


 } ;
}