extern "C" int printf(const char *, ...);
extern "C" { int h(int x); long only(int); }
namespace a { namespace b { extern "C" { int h(int x) { return x + 1; } } int h(double) { return 5; } int k() { return h(3) * 10 + h(2.5); } } }
int h(const char *) { return 9; }
extern "C" int va(int x, ...) { return x; }
int va(const char *) { return 6; }
long only(int x) { return x * 2; }
struct S { int v; friend int fr(S s) { return s.v; } };
extern "C" int fr(int x) { return -x; }
template <class T> int tcall(T t) { return h(t); }
int main() { printf("%d %d %d %d %d\n", a::b::h(1), a::b::h(1.0), h("a"), h(4), a::b::k()); printf("%d %d %ld %d %d\n", va(1, 2, 3), va("q"), only(21), fr(S{8}), fr(8));
  printf("%d %d\n", tcall(6), tcall("s")); int (*p)(int) = h; int (*q)(const char *) = h; int (*r)(int) = &h; printf("%d %d %d\n", p(1), q("a"), r(2)); }
