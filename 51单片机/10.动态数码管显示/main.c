
#include <REGX52.H>

void Delay(xms)	//@12.000MHz
{
	unsigned char data i, j;
while(xms--)
{i = 12;
	j = 169;
	do
	{
		while (--j);
	} while (--i);
}
}
unsigned int shuzi[]={0x3f,0x06,0x5b,0x4f,0x66,0x6d,0x7d,0x07,0x7f,0x6f};
void shuma(unsigned int location,int num)
{
	switch (location)
	{
		case 8:P2_4=0;P2_3=0;P2_2=0;break;
		case 7:P2_4=0;P2_3=0;P2_2=1;break;
		case 6:P2_4=0;P2_3=1;P2_2=0;break;
		case 5:P2_4=0;P2_3=1;P2_2=1;break;
		case 4:P2_4=1;P2_3=0;P2_2=0;break;
		case 3:P2_4=1;P2_3=0;P2_2=1;break;
		case 2:P2_4=1;P2_3=1;P2_2=0;break;
		case 1:P2_4=1;P2_3=1;P2_2=1;break;
	}
	P0=shuzi[num];
	Delay(1);
	P0=0x00;
}


void main()
{
	
	
while(1)
{
shuma(1,1);
	shuma(2,2);
	shuma(3,3);}

}