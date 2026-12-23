int printf(const char *, ...);
typedef unsigned _BitInt(8) u8; typedef _BitInt(8) s8; typedef _BitInt(40) s40;
int a = (u8)200 + (u8)100; int b = (u8)200 * (u8)2; int c = (u8)1 - (u8)2; int d = ~(u8)1; int e = -(u8)1; int f = (u8)200 << 1;
enum { G = (u8)200 + (u8)100, H = (u8)255 + (u8)1 == 0 };
_Static_assert((u8)200 + (u8)100 == 44, "x");
int h = (u8)200 + 100; int i = (u8)200 + (s8)1; long j = (s40)1 << 39; int k = (u8)200 > (s8)-1; int l = (u8)250 + (unsigned _BitInt(9))10;
int main(void) { u8 x = 200, y = 100; printf("%d %d %d %d %d %d %d %d %d %d %ld %d %d %d\n", a, b, c, d, e, f, G, H, h, i, j, k, l, (int)(x + y)); return 0; }
