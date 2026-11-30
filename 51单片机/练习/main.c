#include <REGX52.H>
#include "LCD1602.h"
  void Delay(xms)	//@12.000MHz
{
	unsigned char data i, j;
while(xms--)
{i = 12;
	j = 169;
	do
	{
		while (--j);
	} while (--i);
}
}

//1.点亮一个LED灯 和LED灯闪烁
//void main ()
//{
//while(1)
//{
//P2=0x00;
//Delay(50);
//P2=0xff;
//Delay(50);	
//}
//}


 //LED流水灯
//void main ()
//{
//while(1)
//{
//int i;
//	for(i=0;i<8;i++)
//	{
//	  P2=~(0x01<<i);
//		Delay(i*100);
//		P2=0xff;
//	  Delay(i*100);
//	}
//}
//}

 //按键控制LED灯亮灭(有一点问题)
 void main  ()
 {   
	 unsigned char count=0;
	   LCD_Init();
 while(1)
 {
  
	 
	 if(P3_1==0)
	 {  
		Delay(20);
		 while(P3_1==0);
		 Delay(20);
		 count++;
		 } 
    LCD_ShowNum(1,1,count,2);	 
	 if(count%2==1) 
			 P2=0xaa;
	 else P2=0xff;
	 
	}	  
 
 }

//按键控制LED移动
//void main ()
//{    int i;
//while(1)
//{
//if(P3_1==0)
//{
//  Delay(20);
//	while( P3_1==0) ;
//	Delay(20);
//	    P2=~(0x01<<i);
//	 i++;
//	if(i>7)
//i=0;		
//}

//}

//}

//数码管显示
//   int shuzi[]={0x3f,0x06,0x5b,0x4f,0x66,0x6d,0x7d,0x07,0x7f,0x6f};
//    void shuma(int location,num)
//	{
//	switch(location)
//	{
//		case 1:P2_4=1;P2_3=1;P2_2=1;break;
//		case 2:P2_4=1;P2_3=1;P2_2=0;break;
//		case 3:P2_4=1;P2_3=0;P2_2=1;break;
//		case 4:P2_4=1;P2_3=0;P2_2=0;break;
//		case 5:P2_4=0;P2_3=1;P2_2=1;break;
//		case 6:P2_4=0;P2_3=1;P2_2=0;break;
//		case 7:P2_4=0;P2_3=0;P2_2=1;break;
//		case 8:P2_4=0;P2_3=0;P2_2=0;break;
//	  	  
//	}
//	      P0=shuzi[num];
//	Delay(1);
//	P0=0x00;
//	}

//void main()
//{ 	
//while(1)
//{
//  shuma(1,1);
//	shuma(2,2);
//	shuma(3,3);
//}
//}	

//LCD1602
//void main ()
//{ 
//	 int num=0;
//	   LCD_Init();
//	LCD_ShowString(1,1,"the numble is:");
//while(1)
//{    	 
//   LCD_ShowNum(2,1,num,3);         
//   num++;
//	 Delay(100);
//}
//}	

//定时器时钟
//void main ()
//{
//while(1)
//{

//	
//}
//}

