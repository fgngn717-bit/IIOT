#include <REGX52.H>
sbit Onewire_DQ=P3^7;
unsigned char Askbit;

unsigned char Onewire_Init()
{   unsigned char i;
	  Onewire_DQ=1;
	  Onewire_DQ=0;
	  i = 247;while (--i);  //Delay500us
	   Onewire_DQ=1;
	  i = 32;while (--i);   //Delay70us
    Askbit=Onewire_DQ;
	  i = 247;while (--i);
    return   Askbit;


}
 void Onewire_sendbit(unsigned char Bit)
 { unsigned char i;
	  Onewire_DQ=0;
	  i = 4;while (--i);    //Delay10us
    Onewire_DQ=Bit;
	  i = 24;while (--i);    //Delay50us
	  Onewire_DQ=1;
 }
 
 unsigned char Onewire_receivebit()
 {   unsigned char i;
	 unsigned char Bit;
  	 Onewire_DQ=0;
     i = 2;while (--i);    //Delay5us
     Onewire_DQ=1;
	   i = 2;while (--i);    //Delay5us
	   Bit=Onewire_DQ;
	   i = 24;while (--i);    //Delay50us
	   return Bit;
 } 
 
 void Onewire_sendbyte(unsigned char Byte)
 { unsigned char i;
	 for(i=0;i<8;i++)
	 {
	      Onewire_sendbit(Byte&(0x01<<i));
	 }
 
 
 }
 
unsigned char Onewire_receivebyte()
 {  unsigned char i;
	  unsigned char Byte=0x00;
	   for(i=0;i<8;i++)   
	{  if( Onewire_receivebit())
			Byte|=(0x01<<i);
	}
      return Byte;
 }
 
 
 
 