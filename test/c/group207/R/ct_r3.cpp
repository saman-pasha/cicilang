#include <cstdio>
namespace n1 {
struct Ev { int i; }; struct A { int x; };
struct P { auto f(int x){ return A{x*10}; } Ev &f(Ev &e){ return e; } };
int go(){ P p; Ev e{3}; return p.f(4).x+p.f(e).i; }
}
namespace n2 {
struct Ev { int i; }; struct A { int x; };
struct P { Ev &f(Ev &e){ return e; } auto f(int x){ return A{x*10}; } auto f(long a, int b) { return a + b; } auto g() { return 1; } auto g(int) { return 2.5; } auto g(int, int) const { return A{ 7 }; } };
int go(){ P p; Ev e{3}; return p.f(4).x+p.f(e).i + p.f(1L, 2) + p.g() + (int)(p.g(1) * 2) + p.g(1, 2).x; }
}
namespace n3 {
struct Op { int x; };
auto operator+(Op a, Op b){ struct W { int x; int g(){ return x; } }; return W{a.x+b.x}; }
auto operator-(Op a){ struct W { int x; int g(){ return x * 2; } }; W w{ a.x }; return w; } auto operator*(Op a, int k) { return [=](int z) { return a.x * k + z; }; }
int go(){ auto z = -Op{5}; return (Op{1}+Op{2}).g() + z.g() + (Op{3} * 4)(1); }
}
namespace n4 {
template<class C> int ap(C c){ return c(3,2); }
struct S { static bool cmp(int a,int b){ return a>b; } template<class T> int g(T){ return ap(cmp); } int h() { return ap(cmp); } template <class T> static int k(T) { return ap(cmp) + ap(&cmp) + ap(S::cmp); } };
int go(){ return S().g(1) + S().h() + S::k(2); }
}
namespace n5 {
struct O { [[no_unique_address]] struct Em {} e; int v; }; struct O2 { struct Em {}; [[no_unique_address]] Em e; int v; }; struct O3 { int v; [[no_unique_address]] struct Em { } e; };
int go(){ return sizeof(O) * 100 + sizeof(O2) * 10 + sizeof(O3); }
}
namespace n6 {
int go(){ auto cnt=[n=0](this auto &self){ return ++n; }; cnt(); int k = 1; auto c2 = [k](this auto self) { k += 3; return k; }; auto c3 = [n = 5](this auto &&self, int d) { n += d; return n; }; c3(1); return cnt() * 100 + c2() * 10 + c3(2); }
}
namespace n7 {
int go(){ auto cnt=[n=0](this auto &self){ return ++n; }; cnt(); return cnt(); }
}
namespace n8 {
int go(){ int k = 1; auto c2 = [k](this auto self) { k += 3; return k; }; return c2() * 10 + c2() + k; }
}
namespace n9 {
int go(){ auto c3 = [n = 5](this auto &&self, int d) { n += d; return n; }; c3(1); return c3(2); }
}
namespace n10 {
struct T { int v; }; int go(){ auto f = [t = T{2}, a = 3](this auto &self, int d) -> int { t.v += d; a--; if (d > 0) return self(d - 1); return t.v * 10 + a; }; return f(3); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
}
