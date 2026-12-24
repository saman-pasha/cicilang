int a[(int)3.5f]; int b[(int)(float)3.5]; int c[(int)3.5L]; int d[(int)(long double)3.5]; int e[(int)(double)3.5];
int f[(int)3.5];
int a1[(int)(2.5f)]; int a2[(int)(long double)2.5L]; int a3[(int)(float)2.5f];
void g(void) { static int x[(int)(float)1.5]; static int y[(int)1.5f]; (void)x; (void)y; }
typedef int T[(int)(float)1.0]; struct S { int m[(int)(float)1.0], n[(int)2.0f]; };
enum { E1 = (int)(float)1.0, E2 = (int)2.0f };
_Static_assert((int)(float)1.0, ""); _Static_assert((int)1.0f, "");
