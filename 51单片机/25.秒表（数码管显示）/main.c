#include <REGX52.H>
#include "Timer0.h"
#include "Delay.h"
#include "Key.h"
#include "Nixie.h"
#include "AT24C02.h"
unsigned char Keynum,M;
unsigned char Min=0,Sec=0,MiniSec=0;

void main()
{
	Timer0_Init();
while(1)
{
Keynum=Key();
	if(Keynum==1){
	M=!M;}
	if(Keynum==2){
	Min=0,Sec=0,MiniSec=0;
	}
	if(Keynum==3)
	{
	AT24C02_WriteByte(0,Min);
		Delay(5);
	AT24C02_WriteByte(1,Sec);
		Delay(5);
	AT24C02_WriteByte(2,MiniSec);
		Delay(5);
	}
	if(Keynum==4)
	{
	Min=AT24C02_ReadByte(0);
	Sec=AT24C02_ReadByte(1);
	MiniSec=AT24C02_ReadByte(2);
	
	}
  Nixie_Set(1,Min/10);
	Nixie_Set(2,Min%10);
	Nixie_Set(3,11);
	Nixie_Set(4,Sec/10);
	Nixie_Set(5,Sec%10);
	Nixie_Set(6,11);
  Nixie_Set(7,MiniSec/10);
	Nixie_Set(8,MiniSec%10);


}  
	

}

void Sec_Loop()
{
	if(M){
		MiniSec++;
		if(MiniSec>=100)
		{
		MiniSec=0;
			Sec++;
		}
		if(Sec>=60)
		{
	    Sec=0;	
			Min++;}
			if(Min>=60)
			{
			Min=0;
				Sec=0;
				MiniSec=0;
			}
		}}
	 

void Timer0_Fun() interrupt 1
{
static unsigned int Num1,Num2,Num3;
	TL0 = 0x18;				//设置定时初始值
	TH0 = 0xFC;		
	Num1++;
	

if(Num1>=20)
{
Num1=0; 
	Key_Loop();
}
Num2++;
if(Num2>=2)
{
Num2=0; 
	Nixie_Loop();
}
Num3++;
if(Num3>=10)
{
Num3=0; 
Sec_Loop();
}
}