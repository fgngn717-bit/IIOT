#include <REGX51.H>
void Delay(unsigned int xms)	//@12.000MHz
{
	unsigned char data i, j;
while(xms)
{i = 12;
	j = 169;
	do
	{
		while (--j);
	} while (--i);xms--;}
}

void main ()
{
	while (1)
	{
	if(P3_1==0)
	{ Delay(20);
		while(P3_1==0);
		 Delay(20);
		
		P2--;//P2默认为1111 1111
		
		
			
	
	
	}
	}
		
}
