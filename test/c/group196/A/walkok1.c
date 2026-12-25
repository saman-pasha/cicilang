/* A function whose last `;' is lost says that word alone: what stands before it is valid and has no stop (1.6.218). Each line here had one in a function that another
   error stopped: a cast after a condition's `)', a type after _Alignof and in _Generic, two literals of two kinds side by side, _BitInt's width, C23's constexpr and
   thread_local, whose tokens are names, and asm goto */
struct P { int a, b; };
#define KIND(x) _Generic((x), int: 1, unsigned int: 2, double: 3, default: 9)
int f1(int x) { if (x) (void)x; else x = 2; while (x--) (void)0; return 1 }
int f2(void) { int n = _Alignof(struct P) + (int)alignof(double); return n }
int f8(void) { return (int)alignof(double) }
int f3(void) { return KIND(1) + KIND(1.5) + _Generic(1u, unsigned: 3, int: 4) }
int f4(void) { return (int)sizeof(U"\x10ffff" "a") + (int)sizeof(u"b" "a") }
int f5(void) { _BitInt(7) a = 3; unsigned _BitInt(12) b = 95; return (int)a + (int)b }
int f6(void) { constexpr int k = 3; thread_local static int tl = 2; static thread_local int tm = 1; return k + tl + tm }
int f7(int x) { __asm__ goto("nop" : : : : l); return x; l: return 1 }
int main(void) { return f1(1) }
