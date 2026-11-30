#include <REGX52.H>
#include "UART.h"
#include "DELAY.h"

unsigned int shuzi[]={0x3f,0x06,0x5b,0x4f,0x66,0x6d,0x7d,0x07,0x7f,0x6f};

void shuma(unsigned int location,int num)
{
    switch (location)
    {
        case 8: P2_4=0; P2_3=0; P2_2=0; break;
        case 7: P2_4=0; P2_3=0; P2_2=1; break;
        case 6: P2_4=0; P2_3=1; P2_2=0; break;
        case 5: P2_4=0; P2_3=1; P2_2=1; break;
        case 4: P2_4=1; P2_3=0; P2_2=0; break;
        case 3: P2_4=1; P2_3=0; P2_2=1; break;
        case 2: P2_4=1; P2_3=1; P2_2=0; break;
        case 1: P2_4=1; P2_3=1; P2_2=1; break;
    }
    P0=shuzi[num];
    Delay(1);
    P0=0x00;                     
}

int A=1;
int count=0;  
int C=3;


// 假设的串口中断服务函数
void UART_ISR() interrupt 4
{
    if(RI)
    {
        C = SBUF;
        RI = 0;
        // 确保这里没有意外修改 A 的代码
    }  
}

void main()
{     int B;
    UART_Init(); 
    EA=1; // 开启总中断
    ES=1; // 开启串口中断
    
    while(1)	     
    {    
        if(RI==1) //RI为接收中断请求标志位
        {            
            C=SBUF; 
            RI=0;
        } 	         	      	
        B=C; 
        shuma(8,B); // 显示接收到的串口数据C
           
        if(A != C)
        { 
            if(P3_2==0)  
            {
                Delay(20);
                while(P3_2==0); // 等待按键释放
                Delay(20);
                count++; // 切换模式
            }
            if(count % 2 == 1)
            { 
                if(P3_1==0)
                {
                    Delay(20);
                    while(P3_1==0); // 等待按键释放
                    Delay(20);
                    if(A > 0) // 防止A小于0
                        A--;
                }
            }
            if(count % 2 == 0)
            { 
                if(P3_1==0)
                {
                    Delay(20);
                    while(P3_1==0); // 等待按键释放
                    Delay(20);
                    if(A < 9) // 防止A超过9
                        A++;
                }
            }
        }
        shuma(1,A); // 显示A的值
    }		 
}


   

