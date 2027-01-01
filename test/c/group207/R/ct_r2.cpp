#include <cstdio>
#include <utility>
#include <vector>
namespace n1 {
struct P { int i; int s[2]; };
int go(){ int t=0; for(auto [i,s]=P{1,{2,3}}; int c:s) t+=c+i; return t; }
}
namespace n2 {
struct P { int i; int s[2]; }; P g = { 1, { 2, 3 } };
int go(){ int t=0; for(auto &[i,s]=g; int &c:s) { c += i; t+=c; } for (const auto &[a, b] = g; auto c : b) t += c * a; for (int k = 2; int c : g.s) t += c * k; return t; }
}
namespace n3 {
std::pair<int, std::vector<int>> mk() { return { 2, { 3, 4 } }; }
int go(){ int t=0; for (auto [n, v] = mk(); auto &x : v) { x *= n; t += x; } for (auto [n, v] = mk(); auto x : v) { if (x == 3) continue; t += x + n; } return t; }
}
namespace n4 {
struct Op { int x; };
auto add(Op a, Op b){ struct W { int x; int g(){ return x; } }; return W{a.x+b.x}; }
int go(){ return add(Op{1}, Op{2}).g(); }
}
namespace n5 {
struct Op { int x; };
auto operator+(Op a, Op b){ struct W { int x; int g(){ return x; } }; return W{a.x+b.x}; }
int go(){ auto w = operator+(Op{1}, Op{2}); return w.g(); }
}
namespace n6 {
struct Op { int x; };
auto operator+(Op a, Op b){ struct W { int x; }; return W{a.x+b.x}; }
int go(){ return (Op{1}+Op{2}).x; }
}
namespace n7 {
struct Op { int x; auto operator-() { struct W { int x; int g(){ return x; } }; return W{ x }; } };
int go(){ return (-Op{1}).g(); }
}
namespace n8 {
struct Op { int x; };
auto operator+(Op a, Op b){ return [a, b] { return a.x + b.x; }; }
int go(){ return (Op{1}+Op{2})(); }
}
namespace n9 {
struct Op { int x; }; int g = 5;
auto &operator+(Op a, Op b){ return g; } decltype(auto) operator-(Op a, Op b) { return (g); } const auto &operator*(Op a, Op b) { return g; }
int go(){ (Op{1}+Op{2}) = 7; (Op{1} - Op{2})++; return g + Op{1} * Op{2}; }
}
namespace n10 {
template<class C> int ap(C c){ return c(3,2); }
struct S { static bool cmp(int a,int b){ return a>b; } int h() { return ap(cmp); } };
int go(){ return S().h(); }
}
namespace n11 {
template<class C> int ap(C c){ return c(3,2); }
struct S { static bool cmp(int a,int b){ return a>b; } template<class T> int g(T){ return ap(cmp); } };
int go(){ return S().g(1); }
}
namespace n12 {
template<class C> int ap(C c){ return c(3,2); }
struct S { static bool cmp(int a,int b){ return a>b; } template<class T> int g(T t){ return t; } };
template <class T> struct Q { static bool cmp(T a, T b) { return a > b; } int h() { return ap(cmp); } template <class U> int k(U) { return ap(cmp); } };
int go(){ return S().g(1) + Q<int>().h() + Q<int>().k(2.5); }
}
namespace n13 {
template<class C> int ap(C c){ return c(3,2); } int ap2(bool (*f)(int, int)) { return f(3, 2); }
struct S { static bool cmp(int a,int b){ return a>b; } template<class T> int g(T){ bool (*p)(int, int) = cmp; auto q = cmp; return ap2(cmp) + p(3, 2) + q(3, 2) + ap(&cmp); } };
int go(){ return S().g(1); }
}
namespace n14 {
struct O { [[no_unique_address]] struct Em {} e; int v; };
int go(){ return sizeof(O); }
}
namespace n15 {
struct O2 { struct Em {}; [[no_unique_address]] Em e; int v; }; struct O3 { int v; [[no_unique_address]] struct Em { } e; }; struct O4 { [[no_unique_address]] struct Em { int f() { return 3; } } e; int v; }; struct O5 { [[no_unique_address]] struct { } e; int v; }; struct O6 { [[no_unique_address]] struct E2 { long a; char c; } e; char v; };
int go(){ O4 o; return sizeof(O2) * 10 + sizeof(O3) + sizeof(O4) * 100 % 7 + o.e.f() + sizeof(O5) + sizeof(O6); }
}
namespace n16 {
int go(){ int x=1; auto can=[&](auto v){ return requires { x+v; }; }; printf("%d ", can(1)); return 0; }
}
namespace n17 {
int go(){ int x=1; auto can=[=](int v){ return requires { x+v; }; }; printf("%d ", can(1)); return 0; }
}
namespace n18 {
int go(){ int x=1; bool b = requires { x + 1; }; printf("%d ", b); return 0; }
}
namespace n19 {
struct S { int d = 3; template <class T> bool can(T t) { return requires { d + t; }; } bool c2() { return requires { d + 1; }; } template <class T> bool c3(T t) { return requires { this->d + t; }; } template <class T> bool c4(T t) { return requires { g(t); }; } void g(int) { } };
int go(){ S s; printf("%d %d %d %d %d ", s.can(1), s.c2(), s.c3(2), s.c4(1), s.c4("a")); return 0; }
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
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
  printf(" = %d\n", n14::go());
  printf(" = %d\n", n15::go());
  printf(" = %d\n", n16::go());
  printf(" = %d\n", n17::go());
  printf(" = %d\n", n18::go());
  printf(" = %d\n", n19::go());
}
