#include <REGX52.H>
#include "Delay.h"
    
unsigned char key()
{    
           unsigned char sz=0;   
if(P3_1==0){Delay(20);while(P3_1==0);Delay(20);sz=1;}
if(P3_0==0){Delay(20);while(P3_0==0);Delay(20);sz=2;}
if(P3_2==0){Delay(20);while(P3_2==0);Delay(20);sz=3;}
if(P3_3==0){Delay(20);while(P3_3==0);Delay(20);sz=4;}

                           return sz;
}

