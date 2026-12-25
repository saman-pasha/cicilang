// WHAT A LAMBDA WITH NO CAPTURE MAY NAME ([basic.def.odr]/5, [expr.prim.lambda.capture]/7): a constant's value at each place that reads it, any name in an
// operand that is not evaluated, and `decltype(kc)' beside such a read; a name that the body declares again is another object.
extern "C" int printf(const char *, ...);
template <class A, class B> struct sm { static const int v = 0; }; template <class A> struct sm<A, A> { static const int v = 1; };
namespace l2 {
struct S { char c; int f() noexcept { return 1; } };
int run() { S s; int x = 3; double d = 2;
    auto a = [] { return noexcept(s.f()) + noexcept(x + 1); };
    auto b = [] { return alignof(decltype(d)) + sizeof(x + 1L) + sizeof(s.c) + sizeof x; };
    auto c = [] { decltype(x) y = 1; decltype((x)) z = y; return z; };
    printf("%d\n", (int)(a() + b() + c())); return 0; }
}
namespace l3 {
struct S { int m; int f(int) noexcept; };
int use(const int &r) { return r; }
int run() { const int kc = 7; const S cs = {4}; int x = 2; const double kd = 2.5;
  auto a = [=] { return (int)sizeof(kc) + sm<decltype(kc), const int>::v; };
  auto b = [] { return kc * 2 + (int)sizeof(kc) + (int)alignof(decltype(kc)) + sm<decltype((kc)), const int &>::v; };
  auto c = [=] { return use(kc) + (int)sizeof(kc); };
  auto d = [] { return (int)sizeof(cs) + (int)sizeof(cs.m) + noexcept(use(kc)); };
  auto f = [&] { x += (int)sizeof(x); return x + (int)sizeof(kd); };
  printf("%d %d %d %d %d\n", a(), b(), c(), d(), f());
  printf("%d %d %d\n", (int)sizeof(a), (int)sizeof(b), (int)sizeof(c)); return 0; }
}
namespace l5 {
int run() { const int kc = 7; int x = 1;
  auto b = [] { return kc * 10 + sm<decltype((kc)), const int &>::v; };
  auto b2 = [] { return kc * 10 + sm<decltype(kc), const int>::v; };
  auto b3 = [] { return kc * 10 + (int)sizeof(kc) + (int)alignof(decltype(kc)); };
  auto b4 = [] { return kc * 10 + noexcept(kc + 1); };
  printf("%d %d %d %d\n", b(), b2(), b3(), b4());
  return 0; }
}
namespace l6 {
template <int N> struct K { char c[N]; };
int run() { const int kc = 7; constexpr long kl = 3; enum { E = 4 }; const double kd = 2.0;
  auto b = [] { K<kc> k; decltype(kc) z = kc; return (int)sizeof(k) + (int)sizeof(decltype(K<kc>())) + z; };
  auto c = [] { return kl * 10 + sm<decltype(kl), const long>::v + sm<decltype((kl)), const long &>::v; };
  auto d = [] { int a = kc; { char kc = 1; a += sm<decltype(kc), char>::v * 100 + kc; } return a; };
  auto e = [] { return [] { return kc + sm<decltype(kc), const int>::v; }() + E; };
  auto f = [](auto x) { return x + kc + sm<decltype((kc)), const int &>::v; };
  auto g = [=] { return [=] { return kc + sm<decltype((kc)), const int &>::v; }(); };
  printf("%d %d %d %d %d %d\n", b(), (int)c(), d(), e(), f(1), g());
  return 0; }
}
namespace l7 {
template <int N> struct K { char c[N]; static int s() { return N; } };
template <int N> int tf() { return N; }
struct A2 { int a[3]; };
int run() { const int kc = 7; const bool kb = true; int v = 7;
  auto b = [] { K<kc> k; return (int)sizeof(k) + K<kc>::s() + tf<kc>(); };
  auto c = [](int v) { switch (v) { case kc: return 1; case kc + 1: return 2; } return 0; };
  auto d = [] { static_assert(kb); if constexpr (kb) return 3; else return 4; };
  auto e = [] { enum { Q = kc }; return (int)Q; };
  auto f = [] { int a[kc] = {}; return (int)sizeof a + a[kc - 1]; };
  auto g = [] { int s = 0; for (int i = 0; i < kc; ++i) s += kc; while (s > kc) s -= kc; return s; };
  auto h = [] { int x{kc}; int y(kc); int z = {kc}; return x + y + z; };
  auto j = [] { return kb ? kc : 0; };
  auto k = [] { return -kc + !kb + int(kc) + int{kc}; };
  auto l = [] { return tf<kc>; };
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", b(), c(v), c(8), d(), e(), f(), g(), h(), j(), k(), l()());
  return 0; }
}
namespace l8 {
struct V { void val(int x) { v += x; } void ld(const long &x) { v += x; } int v = 0; int w(int a, int b = 2) { return a * b; } };
struct Q { int q; Q(int x) : q(x) {} };
int f1(Q q) { return q.q; } int f2(int a, ...) { return a; } int ov(int a) { return a; } int ov(double a) { return 2; }
template <class T> T sq(T x) { return x * x; }
int run() { const int kc = 7; constexpr long kl = 3; const char kh = 'c'; enum E { e1 = 4 }; const E ke = e1; const double kd = 2.5; int x = 1;
  auto a = [] { V v; v.val(kc); v.ld(kc); return v.v + v.w(kc); };
  auto b = [] { return ov(kc) + sq(kc) + sq<long>(kl) + f2(kc, kl); };
  auto c = [] { int (*p)(int) = ov; return p(kc) + (*p)(kc); };
  auto d = [] { Q q = Q(3); q.q = kc; q.q += kc; return q.q; };
  auto e = [] { int a[3] = { kc, kc + 1, (int)kl }; a[kl - 1] = kh; return a[0] + a[1] + a[2]; };
  auto g = [] { E z = ke; return z == ke ? kc : 0; };
  auto h = [=] { return x + kc; };
  auto i = [=] { switch (x) { case kc: return 1; } return kc; };
  auto j = [] { return [](int y) { return y + kc; }(kc); };
  auto k = [] { int s = 0; do { s += kl; } while (s < kc); return s; };
  printf("%d %d %d %d %d %d %d %d %d %d\n", a(), (int)b(), c(), d(), e(), g(), h(), i(), j(), k());
  printf("%d %d\n", (int)sizeof(h), (int)sizeof(i));
  return 0; }
}
namespace l9 {
int run() { const int kc = 7; int r = 0;
  auto d = [] { int a = 0; { char kc = 1; a += sm<decltype(kc), char>::v * 100 + (int)sizeof(kc); } return a; };
  auto e = [] { int a = kc; { char kc = 1; a += sm<decltype(kc), char>::v * 100 + (int)sizeof(kc); } return a; };
  { char kc = 1; r = sm<decltype(kc), char>::v; }
  printf("%d %d %d\n", d(), e(), r); return 0; }
}
namespace l10 {
int run() { const int kc = 7;
  auto a = [] { int s = kc + sm<decltype(kc), const int>::v; for (char kc = 0; kc < 2; ++kc) s += sm<decltype(kc), char>::v; { int b[kc]; s += (int)sizeof b; } return s; };
  auto b = [&] { int s = kc; { const int kc = 3; int b[kc]; s += (int)sizeof b; } int c[kc]; return s + (int)sizeof c; };
  printf("%d %d\n", a(), b()); return 0; }
}
namespace l11 {
int run() { const int kc = 7;
  auto a = [] { int s = 0; for (char kc = 0; kc < 2; ++kc) s += sm<decltype(kc), char>::v; return s; };
  auto b = [] { int s = 0; for (char kc = 0; kc < 2; ++kc) s += kc; return s; };
  auto c = [] { int s = 0; for (char kc = 0; kc < 2; ++kc) s += (int)sizeof(kc); return s + kc; };
  auto d = [] { int s = kc; { short kc = 9; s += kc; } return s; };
  int s = 0; for (char kc = 0; kc < 2; ++kc) s += sm<decltype(kc), char>::v;
  printf("%d %d %d %d %d\n", a(), b(), c(), d(), s); return 0; }
}
namespace l12 {
int run() { const int kc = 7;
  auto a = [] { return [](char kc) { return sm<decltype(kc), char>::v; }(1) + kc; };
  auto b = [] { return [kc = 2.0] { return sm<decltype(kc), double>::v; }() + kc; };
  auto c = [] { int s = kc; if (char kc = 1) s += sm<decltype(kc), char>::v; return s + sm<decltype(kc), const int>::v; };
  printf("%d %d %d\n", a(), b(), c()); return 0; }
}
int main() { l2::run(); l3::run(); l5::run(); l6::run(); l7::run(); l8::run(); l9::run(); l10::run(); l11::run(); l12::run(); return 0; }
