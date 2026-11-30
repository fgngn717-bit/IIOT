#include <REGX52.H>
#include "Delay.h"
#include "MatrixLED.h"  
unsigned char tuhua[]={0x00,0x6e,0x97,0x97,0x6e,0x00,0x00,0x00,
											 0x00,0x04,0x6b,0x96,0x97,0x6c,0x18,0x00,
											 0x00,0x04,0x6b,0x96,0x97,0x6a,0x0c,0x00
}       ;

       unsigned char i=0,k=0,count=0;  
void main ()
{    MatrixLED_Init();  
while(1)          
{
	
	        
	

	for(i=0;i<8;i++)
 {MatrixLED_Showcolumn(i,tuhua[i+k]);
   } count++;
if(count>30)
{
count=0;
	k+=8;
	if(k>16)
		k=0;
}	
 
	
}

}