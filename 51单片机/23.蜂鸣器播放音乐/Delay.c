// 修改后的 Delay.c 文件
#include <REGX52.H>

void Delay_Init() {
    TMOD |= 0x10;  // 设置定时器 1 为模式 1
    TH1 = (65536 - 1000) / 256;  // 1ms 初值
    TL1 = (65536 - 1000) % 256;
}

void Delay(unsigned int xms) {
    unsigned int i;
    for (i = 0; i < xms; i++) {
        TR1 = 1;  // 启动定时器 1
        while (!TF1);  // 等待溢出
        TF1 = 0;  // 清除溢出标志
        TH1 = (65536 - 1000) / 256;  // 重新装载初值
        TL1 = (65536 - 1000) % 256;
    }
    TR1 = 0;  // 停止定时器 1
}