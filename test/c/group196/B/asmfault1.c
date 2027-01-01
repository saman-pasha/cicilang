int f1(int x) { asm("%2" : "=r"(x) : "0"(x)); return x; }
int f2(int x) { asm("" : "r"(x)); return x; }
int f3(int x) { asm("" : "=z"(x)); return x; }
int f4(int x) { asm("%0" : "=r"(3)); return x; }
int f5(int x) { asm("" : : "=r"(x)); return x; }
int f6(int x) { asm("" : : "1"(x)); return x; }
int f7(int x) { asm("%[a]" : [b] "=r"(x)); return x; }
int f8(int x) { asm("" : [b] "=r"(x) : [b] "r"(x)); return x; }
int f9(int x) { asm("" : "=r"(x) : "Z"(x)); return x; }
int f10(int x) { asm("%" : "=r"(x)); return x; }
int f11(int x) { asm("%%eax %z0" : "+r"(x)); return x; }
int f12(void) { struct S { int a[3]; } s; asm("" : "=r"(s)); return 0; }
int f13(int x) { asm goto("" : : : : l); l: return x; }
int f14(int x) { asm("" : : "m"(3)); return x; }
int f15(int x) { asm("" : "=a"(x) : : "eax"); return x; }
int f16(int x) { asm("" : "=&r"(x) : "i"(x)); return x; }
