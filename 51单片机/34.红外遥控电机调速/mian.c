#include <REGX52.H>
#include "Delay.h"
#include "SHUMA.h"
#include "JUZHEN.h"
#include "TIME1.h"
#include "KEY.h"
#include "MOTOR.h"
#include "IR.h"


unsigned char Command,speed=0; 
void main ()
{    Motor_Init();
	   IR_Init();
while(1)
{   
	  shuma(1,speed); 
	if(IR_GetDateFlag())
	{  
		  Command=IR_GetCommand();
		  if(	Command==IR_0) speed=0;
			if(	Command==IR_1) speed=1;
			if(	Command==IR_2) speed=2;
			if(	Command==IR_3) speed=3;

	   if(speed==0)Motor_SetSpeed(0);
		 if(speed==1)Motor_SetSpeed(50);
		 if(speed==2)Motor_SetSpeed(75);
		 if(speed==3)Motor_SetSpeed(100);
	}
	
       
}
}

 
