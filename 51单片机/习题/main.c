#include <REGX52.H>
#include "Delay.H"
#include "LCD1602.H"
#include "juzhen.H"
#include <intrins.h>  // 大小写正确！

unsigned int n, keynum, mode = 1;
unsigned char led = 0xFe;  // 单独存LED状态，灭灯后能恢复

void main()
{
    P2 = led;  // 初始状态

    while(1)
    {
        keynum = f();  // 矩阵键盘

        // ================== 按键切换模式 ==================
        if(keynum == 1)
        {
            mode++;
            if(mode == 4)
                mode = 1;

            Delay(200);  // 消抖！防止乱跳
        }

        // ================== 模式1：右移 ==================
        if(mode == 1)
        {
            led = _cror_(led, 1);  // 用变量保存
            P2 = led;
            Delay(150);  // 必须延时！
        }

        // ================== 模式2：左移 ==================
        else if(mode == 2)
        {
            led = _crol_(led, 1);
            P2 = led;
            Delay(150);
        }

        // ================== 模式3：全灭 ==================
        else if(mode == 3)
        {
            P2 = 0xFF;  // 全灭
        }
    }
}