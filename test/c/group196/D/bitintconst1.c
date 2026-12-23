int printf(const char *, ...);
typedef _BitInt(5) s5; typedef unsigned _BitInt(3) u3; typedef _BitInt(40) s40; typedef unsigned _BitInt(37) u37;
int a = (s5)20; int b = (u3)9; long c = (s40)(1L << 39); long d = (u37)-1; int e = (s5)15 + (s5)1; int f = ~(u3)2; long g = (s40)1 << 39; int h = (u3)5 * (u3)3; int i = (s5)-16 / (s5)-1;
long j = (u37)1 << 36; int k = (u3)7 + 1u; long l = (s40)549755813887 + 1; _BitInt(5) m = 20; unsigned _BitInt(3) n[2] = {9, 7}; int o = (s5)100 >> 1; int p = -(s5)-16;
enum { Q = (u3)9, R = (s5)20 < 0 }; int arr[(u3)10];
int main(void) { printf("%d %d %ld %ld %d %d %ld %d %d %ld %d %ld %d %d %d %d %d %d %d %d\n", a, b, c, d, e, f, g, h, i, j, k, l, (int)m, (int)n[0], (int)n[1], o, p, Q, R, (int)sizeof arr);
  switch ((s5)20) { case -12: printf("ok\n"); } int v = 20; printf("%d %d\n", (int)(s5)v, (int)(u3)(v + 3)); return 0; }
