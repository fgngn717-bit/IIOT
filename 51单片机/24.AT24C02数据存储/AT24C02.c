#include <REGX52.H>
#include "I2C.h" 



void AT24C02_WriteByte(unsigned char Wordaddress,Date)
{    
     I2C_Start();
	   I2C_SendByte(0xa0);
	   I2C_ReceiveAck();
	   I2C_SendByte( Wordaddress);
	   I2C_ReceiveAck();
	   I2C_SendByte( Date);
	   I2C_ReceiveAck();
	   I2C_Stop ();
}
unsigned char AT24C02_ReadByte  (unsigned char Wordaddress)
{     unsigned char date;
      I2C_Start();
	    I2C_SendByte(0xa0);
	    I2C_ReceiveAck();
	    I2C_SendByte( Wordaddress);
	    I2C_ReceiveAck();
	    I2C_Start();
	    I2C_SendByte(0xa1);
	    I2C_ReceiveAck();
	    date=I2C_Receive();
	    I2C_SendAck(1);
	    I2C_Stop ();
	
return  date;
}
