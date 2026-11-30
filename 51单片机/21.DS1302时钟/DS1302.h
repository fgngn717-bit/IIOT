#ifndef __DS1302_H__
#define __DS1302_H__
      void DS1302_Init() ;
      void DS1302_writebyte(unsigned char command,unsigned char date);
		  unsigned char DS1302_readbyte(unsigned char command);
      void DS1302_settime();
			void DS1302_readtime();
			extern unsigned char TIME[];
#endif