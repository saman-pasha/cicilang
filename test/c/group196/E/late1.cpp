// 1.6.196: a namespace's name that is declared after its use is the outer one
extern "C" int printf(const char *, ...);
enum { A = 1 }; int v = 2; struct S { int k = 3; }; typedef int T; enum E { EA = 4 }; static int w = 10; int f(int) { return 1; }
namespace n {
  int k() { S s; E e = EA; T t = 5; w++; return A * 1000 + v * 100 + s.k * 10 + e + t; }
  struct C { int m() { return A + v; } int q = v; };
  template <class X> int tf(X x) { return x + v + A; }
  int g(int a = v) { return a; }
  enum { A = 9 }; int v = 7; struct S { int z = 6; }; typedef long T; enum E { EA = 8 }; extern int w; int w = 20;
  int k2() { S s; E e = EA; T t = 5; return A * 1000 + v * 100 + s.z * 10 + e + t + (sizeof(T) == 8) + w; }
  namespace in { int k3() { return v + A; } int v = 70; int k4() { return v + A; } }
}
namespace n { int k5() { return v * A; } }
namespace q { int k() { return v; } namespace r { int k() { return v; } int v = 1000; int k2() { return v; } } int v = 100; int k2() { return v; } }
int main() { printf("%d %d %d %d %d %d\n", n::k(), n::C().m(), n::C().q, n::tf(1), n::g(), w); printf("%d %d %d %d %d\n", n::k2(), n::in::k3(), n::in::k4(), n::k5(), n::v); printf("%d %d %d %d\n", q::k(), q::r::k(), q::r::k2(), q::k2()); }
