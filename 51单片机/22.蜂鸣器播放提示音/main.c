#include <REGX52.H>
#include "SHUMA.h"
#include "JUZHEN.h"
#include "DELAY.h"
#include "BUZZER_TIME.h"


unsigned int keynum;


void main ()
{   shuma(1,0); 
while(1)
{  
	keynum=f();
	if(keynum)
	{  

Buzzer_Time(100);
		shuma(1,keynum);	  
}			        
}
  }