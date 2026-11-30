#include <REGX52.H>
sbit  DS1302_SCLK=P3^6;
sbit DS1302_IO=P3^4;
sbit DS1302_CE=P3^5;

#define DS1302_SECOND 0X80
#define DS1302_MINUTE 0X82
#define DS1302_HOUR   0X84
#define DS1302_DATE   0X86
#define DS1302_MONTH  0X88
#define DS1302_DAY    0X8A
#define DS1302_YEAR   0X8C
#define DS1302_WP     0X8E


unsigned char TIME[]={25,3,21,8,55,59,5} ;
void DS1302_Init()
{           DS1302_SCLK=0;
   DS1302_CE=0;
	 

}
void DS1302_writebyte(unsigned char command,unsigned char date)
{    
    unsigned char i;
	
	DS1302_CE=1;
	for(i=0;i<8;i++)
	{   
		  
	      DS1302_IO=command&(0x01<<i);
		  DS1302_SCLK=1; DS1302_SCLK=0;       
		  
	}   
   
	                    
	for(i=0;i<8;i++)
	{   
		  
	    DS1302_IO=date&(0x01<<i);
		  DS1302_SCLK=1;        
		  DS1302_SCLK=0;	
	}   DS1302_CE=0;
}

unsigned char DS1302_readbyte(unsigned char command)
{          
    unsigned char i,date=0x00; 
    	command|=0X01;
	     DS1302_CE=1;
	  for(i=0;i<8;i++) 
	{   DS1302_IO=command&(0x01<<i);
	    DS1302_SCLK=0;
	     DS1302_SCLK=1; 
	}
    for(i=0;i<8;i++)
	{    
	     DS1302_SCLK=1;
	     DS1302_SCLK=0;
       if( DS1302_IO)   date|=(0x01<<i);
	}
      DS1302_CE=0;
	DS1302_IO=0;
       return date;
}


void DS1302_settime()
{     DS1302_writebyte(DS1302_WP,0x00);
      DS1302_writebyte(DS1302_YEAR,TIME[0]/10*16+TIME[0]%10);
			DS1302_writebyte(DS1302_MONTH,TIME[1]/10*16+TIME[1]%10);
			DS1302_writebyte(DS1302_DATE,TIME[2]/10*16+TIME[2]%10);
			DS1302_writebyte(DS1302_HOUR,TIME[3]/10*16+TIME[3]%10);
			DS1302_writebyte(DS1302_MINUTE,TIME[4]/10*16+TIME[4]%10);
			DS1302_writebyte(DS1302_SECOND,TIME[5]/10*16+TIME[5]%10);
      DS1302_writebyte(DS1302_DAY,TIME[6]/10*16+TIME[6]%10);
      DS1302_writebyte(DS1302_WP,0x80);
}


void DS1302_readtime()
{     unsigned char temp;
	temp= DS1302_readbyte(DS1302_YEAR) ;
	TIME[0]=temp/16*10+temp%16;
	temp= DS1302_readbyte(DS1302_MONTH)  ;
	TIME[1]=temp/16*10+temp%16;
	temp= DS1302_readbyte(DS1302_DATE) ;
	TIME[2]=temp/16*10+temp%16;
	temp= DS1302_readbyte(DS1302_HOUR);
	TIME[3]=temp/16*10+temp%16;
	temp= DS1302_readbyte(DS1302_MINUTE) ;
	TIME[4]=temp/16*10+temp%16;
	temp= DS1302_readbyte(DS1302_SECOND) ;
	TIME[5]=temp/16*10+temp%16;
	temp= DS1302_readbyte(DS1302_DAY) ;
	TIME[6]=temp/16*10+temp%16;


}