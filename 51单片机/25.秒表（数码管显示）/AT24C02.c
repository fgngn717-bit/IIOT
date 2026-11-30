#include <REGX52.H>
#include "I2C.h"

#define AT24C02_ADDRESS  0xA0

/**
* @brief   AT24C02发送的一个字节
*@param     WordAddress发送的地址
*@param     Date发送的数据
*@retval   无
*/
void AT24C02_WriteByte(unsigned char WordAddress,Data)
{
 
	I2C_Start();
	I2C_SendByte(AT24C02_ADDRESS);
	I2C_ReceiveAck();
	I2C_SendByte(WordAddress);
	I2C_ReceiveAck();
	I2C_SendByte(Data);
	I2C_ReceiveAck();
	I2C_Stop();
}

/**
* @brief  AT24C02接收的一个字节
*@param    要WordAddress读出的地址
*@param    要Data读出的数据
*@retval   
*/
unsigned char AT24C02_ReadByte(unsigned char WordAddress)
{
unsigned char Data;
	I2C_Start();
	I2C_SendByte(AT24C02_ADDRESS);
	I2C_ReceiveAck();
	I2C_SendByte(WordAddress);
	I2C_ReceiveAck();
	I2C_Start();
	I2C_SendByte(AT24C02_ADDRESS|0x01);//取第一位
	I2C_ReceiveAck();
	Data=I2C_ReceiveByte();
	I2C_SendAck(1);
	I2C_Stop();
	return Data;

}
