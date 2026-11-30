void Delay(int xms)	
{
    unsigned char data i, j;
    while(xms--)
    {
        // 根据 12MHz 晶振调整循环次数
        i = 2;
        j = 239; 
        do
        {
            while (--j);
        } while (--i);
    }
}