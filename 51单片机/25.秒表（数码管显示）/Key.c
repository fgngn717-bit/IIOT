#include <REGX52.H>
#include "Delay.h"

unsigned char Key_Keynum;
	
unsigned char Key()
{
unsigned char Temp=0;
	Temp=Key_Keynum;
	Key_Keynum=0;
	return Temp;

}

unsigned char Key_start()
{
unsigned char M=0;
if(P3_1==0){M=1;}
if(P3_0==0){M=2;}
if(P3_2==0){M=3;}
if(P3_3==0){M=4;}
	return M;

}

void Key_Loop()
{
static LastByte,NowByte;
	LastByte=NowByte;
	NowByte=Key_start();
	if( LastByte==1&&NowByte==0)
	{
	Key_Keynum=1;
	}
	if( LastByte==2&&NowByte==0)
	{
	Key_Keynum=2;
	}
	if( LastByte==3&&NowByte==0)
	{
	Key_Keynum=3;
	}
	if( LastByte==4&&NowByte==0)
	{
	Key_Keynum=4;
	}
}
