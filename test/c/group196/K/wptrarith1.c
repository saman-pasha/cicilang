void f(void); int g(int); void f2(void);
int main(void) { char b[4]; void *p = b, *q; p = p + 1; p++; p += 2; q = 1 + p; long d = p - (void *)b;
 void (*fp)(void) = f, (*fq)(void) = f2; long e = fp - fq;
 d += (char *)p - b; fp = fp + 1; fp = fp - 1;
 return (int)(d + e) + (g != 0) + (q == p) + (fp == fq); }
void f(void) {} void f2(void) {} int g(int x) { return x; }
