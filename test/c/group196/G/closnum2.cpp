// the order in which the code names closures, a rule a function (G13, 1.6.196)
#include <cstdio>
#include <typeinfo>
#include <utility>
#define SHOW std::printf("%s %s %s\n", typeid(a).name(), typeid(b).name(), typeid(c).name())
#define THREE auto a = [] { return 1; }; auto b = [] { return 2; }; auto c = [] { return 3; }
template <class F> int nm(F) { return 0; }
struct Fn { template <class F> Fn(F, int = 0) {} };
void assigned() { THREE; int v[4]; v[a()] = b(); SHOW; }
void ccast() { THREE; int (*p)() = (int (*)())c; int (*q)() = static_cast<int (*)()>(b); SHOW; std::printf("%d\n", p() + q()); }
void plus() { THREE; int (*p)() = +b; SHOW; std::printf("%d\n", p()); }
void made() { THREE; delete new Fn(c); Fn f(b, a()); SHOW; }
void types() { THREE; std::printf("%s ", typeid(decltype(c)).name()); SHOW; }
void pointed() { THREE; auto *pc = &c; nm(&b); (*pc)(); nm(std::move(a)); SHOW; }
int zero;
int (*given())() { THREE; if (zero) return c; SHOW; return b; }
void loops() { THREE; for (int i = 0; i < 1; i += a()) b(); while (c() < 3) {} SHOW; }
void inner() { THREE; { auto c = [] { return 4; }; c(); } b(); SHOW; auto d = [] {}; auto e = [] {}; std::printf("%s %s\n", typeid(e).name(), typeid(d).name()); }
void bodies() { auto a = [] {}; auto b = [] {}; auto c = [&] { std::printf("%s %s\n", typeid(b).name(), typeid(a).name()); }; c(); }
void moved() { THREE; auto d = std::move(c); b(); d(); nm(std::move(a)); SHOW; }
int main() { bodies(); moved(); assigned(); ccast(); plus(); made(); types(); pointed(); std::printf("%d\n", given()()); loops(); inner(); }
