#include <REGX52.H>
#include "DELAY.H"
unsigned char b[9]={0,10,10,10,10,10,10,10,10};
unsigned int a[]={0x3f,0x06,0x5b,0x4f,0x66,0x6d,0x7d,0x07,0x7f,0x6f,0x00,0x40};

void Nixie_Set(unsigned int location,int num)
{
 b[location]=num;
}

void Nixie(unsigned int location,int num)
{  P0=0x00;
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
    P0=a[num]; 
}

void Nixie_Loop()
{
static unsigned char i=1;
Nixie(i,b[i]);	
	i++;
if(i>=9)
{i=1;}

}