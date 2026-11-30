#ifndef __TIME_H__
#define __TIME_H__
void Timer0_Init();
void Timer0_setcounter(unsigned int value) ;
unsigned int Timer0_getcounter();
void Timer0_Run(unsigned char Flag);

#endif