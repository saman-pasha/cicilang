#define MS __attribute__((ms_abi))
int MS f(int, double); int g(int a, double b) { return a + (int)b; }
typedef int (MS *msp)(int, double);
struct ops { msp a; int (*b)(int, double); } o = { f, g };
int MS f(int a, double b) { return a * 10 + (int)b; }
int call(int MS (*p)(int, double)) { return p(1, 2.0); }
msp pick(int k) { return k ? f : 0; }
int printf(const char *, ...);
int main(void) { msp t[2] = { f, 0 }; int (MS *q)(int, double) = &f; printf("%d %d %d %d %d %d\n", o.a(1, 2), o.b(1, 2), call(f), pick(1)(3, 4), t[0](5, 6), q(7, 8)); return _Generic(f, msp: 0, default: 1) + _Generic(&g, msp: 1, int (*)(int, double): 0); }
