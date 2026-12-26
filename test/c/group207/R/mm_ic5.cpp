#include <utility>
struct S { int v; S(int x) : v(x) {} }; struct D : S { using S::S; }; struct P { int a; };
int k(const S &) { return 1; } int k(S &) { return 2; } int k(S &&) { return 3; }
int p(const P &) { return 1; } int p(P &&) { return 2; }
int i(int &&) { return 1; } int i(const int &) { return 2; }
S mk(int x) { return S(x); } D md(int x) { return D(x); } S gq(1); 
auto &&g5 = static_cast<const S &>(md(5)); auto &&g6 = static_cast<const S &>(gq); const S cs(4); const P cp{3}; const int ci = 3; S &&g7 = mk(3);
int main() { return k(g5) + k(g6) * 10 + k(std::move(cs)) * 100 + p(std::move(cp)) * 1000 + i(std::move(ci)) * 10000 + k(g7) * 100000 == 221111 ? 0 : 1; }
int printf(const char *, ...); extern "C" int puts(const char *);
struct Pr { Pr() { char b[8]; int n = k(g5) + k(g6) * 10 + k(std::move(cs)) * 100 + p(std::move(cp)) * 1000 + i(std::move(ci)) * 10000 + k(g7) * 100000; for (int j = 6; j--;) b[j] = '0' + n % 10, n /= 10; b[6] = 0; puts(b); } } pr;
