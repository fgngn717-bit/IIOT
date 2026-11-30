#ifndef __Onewire_H__
#define __Onewire_H__

        unsigned char Onewire_Init() ;
				 void Onewire_sendbit(unsigned char Bit);
				 unsigned char Onewire_receivebit();
				 void Onewire_sendbyte(unsigned char Byte);
				 unsigned char Onewire_receivebyte();
#endif