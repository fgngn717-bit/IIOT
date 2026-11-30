#include <REGX52.H>
sbit I2C_SCL=P2^1;   //串行时钟线   传输时钟信号
sbit I2C_SDA=P2^0;   //串行数据线    传输数据

void I2C_Start ()
{   I2C_SDA=1;
    I2C_SCL=1;
    I2C_SDA=0;
	  I2C_SCL=0;
   
}
void I2C_Stop ()
{
     I2C_SDA=0;	   
     I2C_SCL=1;
	   I2C_SDA=1; 
	   
}
void I2C_SendByte(unsigned char Byte)
{    unsigned char i;
	for(i=0;i<8;i++)
     { I2C_SDA=Byte&(0x80>>i); //将Byte的值传给SDA
			 I2C_SCL=1; 	
				I2C_SCL=0;	   
	      }
      
                   
}

unsigned char I2C_Receive()
{
unsigned char i,Byte=0x00;
	    I2C_SDA=1;
	for(i=0;i<8;i++)
	    {I2C_SCL=1;
	    if(I2C_SDA)
				Byte|=(0x80>>i);   //将SDA的值传给Byte
	    I2C_SCL=0;  }
	return Byte;		
}

void I2C_SendAck(unsigned char Ackbit)
{       I2C_SDA=Ackbit;   
        I2C_SCL=1;        
	      I2C_SCL=0;   
}

unsigned char I2C_ReceiveAck()
{   unsigned char Ackbit;
       I2C_SDA=1;
	     I2C_SCL=1;	     
	Ackbit=I2C_SDA;   //ackbit为0表示应答，1表示不应答
	I2C_SCL=0;
	return  Ackbit;


}