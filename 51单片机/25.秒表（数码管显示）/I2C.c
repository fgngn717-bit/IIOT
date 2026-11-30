#include <REGX52.H>

sbit I2C_SCL=P2^1;
sbit I2C_SDA=P2^0;

/**
* @brief  I2C开始
*@param
*@retval
*/
void I2C_Start()
{
I2C_SDA=1;//SCL始终为0，SDA不确定0或者1
	I2C_SCL=1;
I2C_SDA=0;
	I2C_SCL=0;//开始
}

/**
* @brief   I2C结束
*@param
*@retval
*/
void I2C_Stop()
{
I2C_SDA=0;//SCL始终为0，SDA不确定0或者1
I2C_SCL=1;
	I2C_SDA=1;//结束
}

/**
* @brief  I2C发送的一个字节
*@param
*@retval   发送到的一个字节数
*/  
void I2C_SendByte(unsigned char Byte)
{
unsigned char i;
for(i=0;i<8;i++)
	{
		I2C_SDA=Byte&(0x80>>i);
	I2C_SCL=1;
	I2C_SCL=0;
	}
}

/**
* @brief   I2C接收的一个字节
*@param
*@retval    接收到的一个字节数
*/
unsigned char I2C_ReceiveByte()
{
unsigned char Byte=0x00,i;
	I2C_SDA=1;
	for(i=0;i<8;i++)
	{
	I2C_SCL=1;
	if(I2C_SDA){Byte|=(0x80>>i);}//输出Byte,并判断0与1的输出
	I2C_SCL=0;
	}
	return Byte;
}

/**
* @brief  I2C发送应答
*@param    Ackbit应答位，0为应答，1为非应答
*@retval   无
*/
void I2C_SendAck(unsigned char Ackbit)
{
I2C_SDA=Ackbit;//写入数据
I2C_SCL=1;
	I2C_SCL=0;//写入数据的过程
}

/**
* @brief  I2C接收应答
*@param    无
*@retval   Ackbit接收应答位
*/
unsigned char I2C_ReceiveAck()
{
unsigned char Ack;
	I2C_SDA=1;
I2C_SCL=1;
Ack=I2C_SDA;//读取数据
I2C_SCL=0;
	return Ack;

}	

