#include <functional>
#include <string>
#include <cstdio>
#include <vector>
struct C { int k; C(int a) : k(a) {} operator int() const { return k; } }; struct D : C { D() : C(4) {} }; enum E { X = 3 }; enum class W { A }; union U { int i; };
typedef int (*FP)(int); typedef int (*GP)(const std::string &); typedef int (*VP)(const void *, bool, double); typedef int (*CP)(const C &); typedef int (*CV)(C); typedef int (*AP)(int (&)[3]); typedef int (*IP)(std::initializer_list<int>);
typedef int (*RP)(std::string &&); typedef int (*NP)(int *); typedef int (*DP)(C *); typedef int (*EP)(E); typedef int (*VA)(const char *, ...); typedef int (*FF)(FP); typedef int (*MP)(int C::*);
int f(int a) { return a; } int g(const std::string &s) { return s.size(); } int v(const void *p, bool b, double d) { return !!p + b + d; } int c(const C &x) { return x.k; } int cv(C x) { return x.k; } int ap(int (&a)[3]) { return a[2]; } int il(std::initializer_list<int> l) { return l.size(); }
int rp(std::string &&s) { return s.size(); } int np(int *p) { return p ? *p : -1; } int dp(C *p) { return p->k; } int ep(E e) { return e; } int ff(FP p) { return p(3); } int mp(int C::*p) { D d; return d.*p; }
struct H { FP f; GP g; std::function<int(int, const char *)> h; int (*z[2])(const C &); }; template <class F, class... A> int ap2(F fn, A &&...a) { return fn(std::forward<A>(a)...); }
int main() { FP p = f; GP gp = g; VP vp = v; CP cp = c; CV cvp = cv; AP a = ap; IP i = il; RP r = rp; NP n = np; DP dpp = dp; EP e = ep; VA va = std::printf; FF fp = ff; MP m = mp; C x(5); D d; int arr[3] = {1, 2, 3}; std::string s = "abc"; long lg = 7; const int ci = 9;
 printf("%d %d %d %d %d %d %d\n", p(2.0), p('a'), p(X), p(x), p(lg), p(ci), p(true)); printf("%d %d %d %d\n", gp("ab"), gp(s), gp(std::string(4, 'x')), gp(s + "z")); printf("%d %d %d\n", vp(&x, &x, 1), vp(arr, 0, lg), vp(nullptr, s.size(), 1.5f));
 printf("%d %d %d %d %d %d\n", cp(x), cp(3), cp(d), cvp(4), cvp(d), cvp(x)); printf("%d %d %d %d %d %d\n", a(arr), i({1, 2}), r("abcd"), r(std::move(s)), n(0), n(arr)); printf("%d %d %d %d\n", dpp(&d), dpp(&x), n(nullptr), e(X)); va("%s %d\n", "q", 3); printf("%d %d\n", fp(f), fp([](int q) { return q * 2; })); printf("%d\n", m(&C::k));
 H h = {f, g, [](int q, const char *z) { return q + z[0]; }, {c, c}}; printf("%d %d %d %d %d\n", h.f(3), h.g("abc"), h.h(1, "a"), h.z[1](6), (*h.f)(2)); printf("%d %d %d\n", ap2(f, 3), ap2(g, "abc"), ap2(p, X)); int (&rf)(int) = f; printf("%d\n", rf(4)); std::vector<FP> vf{f}; printf("%d\n", vf[0](8)); }
