#include <REGX52.H>
#include "One wire.h "

#define DS18B20_SKIP_ROM          0XCC
#define DS18B20_CONVERT_T         0X44
#define DS18B20_READ_SCRATCHPAD   0XBE

void DS18B20_ConvertT()
{
  Onewire_Init();
	Onewire_sendbyte(DS18B20_SKIP_ROM);
	Onewire_sendbyte(DS18B20_CONVERT_T );
}

float DS18B20_READT()
{
  unsigned char TLSB,TMSB;
	int temp;
	float T;
	Onewire_Init();
	Onewire_sendbyte(DS18B20_SKIP_ROM);
	Onewire_sendbyte(DS18B20_READ_SCRATCHPAD);
	TLSB=Onewire_receivebyte();
	TMSB=Onewire_receivebyte();
	temp=(TMSB<<8)|TLSB;
	T=temp/16.0;
	return T;
	
	
}