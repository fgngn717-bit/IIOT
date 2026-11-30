#include <REGX52.H>
#include <INTRINS.H>
void Delay100ms()	//@12.000MHz
{
	unsigned char data i, j, k;

	_nop_();
	_nop_();
	i = 5;
	j = 144;
	k = 71;
	do
	{
		do
		{
			while (--k);
		} while (--j);
	} while (--i);
}
void main ()
{
	while(1)
	{
		P2--;//1111 1111
		//1111 1110
		//1111 1101
		//1111 1100
		Delay100ms();
		
	}
}