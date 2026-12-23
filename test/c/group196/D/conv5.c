int a = 2147483651u; short b = 65535u; short c = 65535; signed char d = (unsigned char)200; signed char e = 200; signed char f = 200u; char g = 'a' + 150u;
int h = 4294967295; short i = sizeof(char[40000]); int j = 4294967295ul; int k = 0xffffffff; signed char l = 300u;
void v(int x, short y, unsigned u) { v(0xffffffff, 65535u, 5); x = 4000000000u; y = 40000u; y += 40000u; y = (short)65535u; x = ~0u; x = -1u; signed char q = u ? 200u : 200; x = 2147483648u + 5; y = 0x8000; switch (x) { case 0xffffffff: break; } }
short r(void) { return 0xffffu; }
