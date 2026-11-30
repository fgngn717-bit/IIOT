#include <REGX52.H>
#include "DELAY.h"

sbit Buzzer = P2^5;

// 音符频率对应的定时器初值表
code unsigned int frequant[] = {
    0, 63628, 63731, 63835, 63928, 64021, 64103, 64185,
    64260, 64331, 64400, 64463, 64528, 64580, 64633,
    64684, 64732, 64777, 64820, 64860, 64898, 64934,
    64968, 65000, 65030, 65058, 65085, 65110, 65134,
    65157, 65178, 65198, 65217, 65235, 65252, 65268, 65283
};

// 音乐音符和节拍数组
code unsigned int music[] = {
    13, 4, 13, 4, 20, 4, 20, 4, 22, 4, 22, 4, 20, 8,
    18, 4, 18, 4, 17, 4, 17, 4, 15, 4, 15, 4, 13, 8, 0xff
};

// 音符索引和音乐索引
unsigned int frequanselect = 0;
unsigned int musicselect = 0;

// 主函数
void main() {
    Timer0_Init();
    Delay_Init();  // 初始化延时函数
    while (1) {
        if (music[musicselect] != 0xff) {
            frequanselect = music[musicselect];
            // 重新装载定时器初值
            TL0 = frequant[frequanselect] % 256;
            TH0 = frequant[frequanselect] / 256;
            TR0 = 1;  // 启动定时器

            musicselect++;
            // 根据节拍延时
            Delay(125 * music[musicselect]);

            TR0 = 0;  // 停止定时器
            Buzzer = 1;  // 关闭蜂鸣器

            musicselect++;
            Delay(5);  // 音符间隔
        } else {
            // 音乐播放完，从头开始
            musicselect = 0;
        }
    }
}

// 定时器0中断服务函数
void Timer0_Routine() interrupt 1 {
    
    if (frequanselect > 0 && frequanselect < sizeof(frequant) / sizeof(frequant[0])) // 检查音符索引是否在有效范围内
      {                
        TL0 = frequant[frequanselect] % 256; // 重新装载定时器初值
        TH0 = frequant[frequanselect] / 256;
        
        Buzzer = !Buzzer; // 翻转蜂鸣器引脚电平
    }
}