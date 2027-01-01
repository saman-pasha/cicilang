// a class's static constant of an enumeration's type keeps the type (1.6.214)
extern "C" int printf(const char *, ...);
enum class E { a = 5, b };
struct S { static constexpr E k = E::a; static const E m = E::b; E e; S(E e) : e(e) {}
  int f() { switch (e) { case k: return 1; case m: return 2; } return 0; }
  int g() { return (e == k) + 2 * (e != m) + 4 * (k < e); }
  E h(bool c) { return c ? k : e; }
  int i() { if (e == S::k) return 1; e = k; return e == k; } };
template <class T> struct Tr { using type = T; static constexpr T first = T(5); static bool is(T v) { return v == first; } };
struct U { using enum E; int f(E e) { return e == a ? 1 : e < b; } };
constexpr E gk = E::b; const E gc = E::a;
int w(E e) { switch (e) { case gk: return 1; case gc: return 2; } return (e == gk) + (gc != e); }
int more(); int main() { S s(E::a), t(E::b); printf("%d %d %d %d\n", s.f(), t.f(), s.g(), t.g()); printf("%d %d %d\n", (int) s.h(true), s.i(), t.i()); printf("%d %d %d\n", Tr<E>::is(E::a), U().f(E::a), w(E::b)); printf("%d\n", (int) (S::k) + (S::m == E::b)); switch (t.e) { case S::k: printf("k\n"); break; case S::m: printf("m\n"); } printf("%d\n", more()); }
int ov(int) { return 1; } int ov(E) { return 2; } enum O { o1, o2 }; int ov(O) { return 3; }
struct SO { static constexpr O k = o2; static const O m = o1; int f(O o) { switch (o) { case k: return 1; case m: return 2; } return 0; } static constexpr int n = k; int a[k + 1]; };
int more() { SO s; return ov(S::k) * 100 + ov(SO::k) * 10 + ov(SO::m) + s.f(o1) * 1000 + (int) sizeof(s.a) + SO::n + (SO::k | 4); }
template <E e> struct By { static constexpr E v = e; static constexpr bool is = e == E::a; }; static_assert(By<S::k>::is && By<By<S::k>::v>::is && !By<S::m>::is);
