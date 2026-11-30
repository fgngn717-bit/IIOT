#include <REGX52.H>
#include "TIME.h"
#include "Int0.h"

unsigned char IR_pDate;
unsigned char IR_Date[4];
unsigned int IR_Time;
unsigned char IR_State;
unsigned char IR_DateFlag;
unsigned char IR_RepeatFlag;
unsigned char IR_Address;
unsigned char IR_Command;

// 初始化红外遥控解码
void IR_Init() {
    Timer0_Init();
    Int0_Init();
//    IR_State = 0;
//    IR_pDate = 0;
//    IR_DateFlag = 0;
//    IR_RepeatFlag = 0;
//	IR_Time = 0;
}
// 获取红外数据标志
unsigned char IR_GetDateFlag()
{
    if (IR_DateFlag)
    {
        IR_DateFlag = 0;
        return 1;
    }
    return 0;
}

// 获取红外重复标志
unsigned char IR_GetRepeatFlag()
{
    if (IR_RepeatFlag)
    {
        IR_RepeatFlag = 0;
        return 1;
    }
    return 0;
}

// 获取红外地址
unsigned char IR_GetAddress()
{
    return IR_Address;
}

// 获取红外命令
unsigned char IR_GetCommand()
{
    return IR_Command;
}

// 外部中断 0 服务函数
void Int0_Routine() interrupt 0
{
    if (IR_State == 0)
    {  
        Timer0_setcounter(0);
        Timer0_Run(1);
        IR_State = 1; 
    }
    else if (IR_State == 1)
    {
        IR_Time = Timer0_getcounter();
        Timer0_setcounter(0);
        if (IR_Time > 12442- 1000 && IR_Time < 12442+ 1000)
        {
            IR_State = 2; // 修正赋值语句
        }
        else if (IR_Time > 10368 - 1000 && IR_Time < 10368 + 1000)
        {
            IR_RepeatFlag = 1;
            Timer0_Run(0);
            IR_State = 0;
        }
        else
        {
            IR_State = 1;
        }
    }
    else if (IR_State == 2)
    {
        IR_Time = Timer0_getcounter();
        Timer0_setcounter(0);
        if (IR_Time > 1032 - 1000 && IR_Time < 1032 + 1000)
        {
            IR_Date[IR_pDate / 8] &= ~(0x01 << (IR_pDate % 8));
            IR_pDate++;
        }
        else if (IR_Time > 2074 - 1000 && IR_Time < 2074 + 1000)
        {
            IR_Date[IR_pDate / 8] |= (0x01 << (IR_pDate % 8));
            IR_pDate++;
        }
        else
        {
            IR_pDate = 0;
            IR_State = 1;
        }
        if (IR_pDate >= 32)
        {
            IR_pDate = 0;
            if ((IR_Date[0] == ~IR_Date[1]) && (IR_Date[2] == ~IR_Date[3]))
            {
                IR_Address = IR_Date[0];
                IR_Command = IR_Date[2];
                IR_DateFlag = 1;
            }
            Timer0_Run(0);
            IR_State = 0;
        }
    }
}