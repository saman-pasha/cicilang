#include <cstdio>
#include <dlfcn.h>
typedef int (__attribute__((ms_abi)) *MT)(int);
__attribute__((ms_abi)) int mt(int x) { return x * 3; }
struct S { int v; __attribute__((ms_abi)) int m(int a) { return v + a; } [[gnu::ms_abi]] static int s(int a) { return a * 2; } [[clang::preserve_most]] int pm(int a) const { return v - a; }
  MT f = mt; virtual __attribute__((ms_abi)) int vm(int a) { return a + 100; } virtual ~S() {} };
struct D : S { __attribute__((ms_abi)) int vm(int a) override { return a + 200; } };
__attribute__((ms_abi)) int cb(int (__attribute__((ms_abi)) *f)(int), int x) { return f(x); }
extern "C" __attribute__((regcall)) int rc(int a) { return a + 1; }
template <class T> [[gnu::ms_abi]] T tf(T a, T b) { return a - b; }
namespace n { [[gnu::ms_abi]] int nf(int a, double b) { return a + (int)b; } }
struct T3 { int a[3]; };
__attribute__((ms_abi)) int obj(T3 t, int x) { return t.a[1] + x; }
int kr(int (__attribute__((ms_abi)) &a)(int), int (__attribute__((ms_abi)) *b)(int)) { return a(1) + b(3); }
int main() { S s; s.v = 4; D d; d.v = 1; S *p = &d; T3 t = {{1, 2, 3}}; auto l = &mt; auto &r = mt; int (S::*pm)(int) const __attribute__((preserve_most)) = &S::pm;
  std::printf("%d %d %d %d %d %d\n", mt(1), s.m(2), S::s(3), s.pm(1), s.f(4), p->vm(1));
  std::printf("%d %d %d %d %d %d %d\n", cb(mt, 5), rc(1), tf(9, 4), n::nf(3, 4.5), l(2), r(3), obj(t, 3));
  std::printf("%d\n", (s.*pm)(1));
#ifdef __x86_64__
  std::printf("%d %d\n", dlsym(RTLD_DEFAULT, "_Z2cbPU6ms_abiFiiEi") != nullptr, dlsym(RTLD_DEFAULT, "_Z2krRU6ms_abiFiiEPS_") != nullptr);
#endif
  return kr(mt, mt) - 12; }
