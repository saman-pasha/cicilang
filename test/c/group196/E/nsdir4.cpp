extern "C" int printf(const char *, ...);
int over(int) { return 2; }
struct S { int v; };
int ad(S) { return 1; }
namespace out { int g1() { return over(1); } int (*pf)(int) = over; int g3() { return pf(0) + (*over)(1) * 10; }
 template <class T> int tg(T t) { return over(1) + ad(t); }
 int over(int a) { return 6; } int g2() { return over(1); } int g4() { return tg(S{1}); } }
int main() { printf("%d %d %d %d\n", out::g1(), out::g2(), out::g3(), out::g4()); }
