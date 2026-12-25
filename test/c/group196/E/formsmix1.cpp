#include <cstdio>
namespace p { enum { t = 11 }; namespace q { enum { t = 12 }; int f() { return t * 100 + p::t; } } }
namespace m { enum class p { t = 5 }; int g() { return (int)p::t; } int h() { return ::p::t; } }
template <class D> struct Crtp { friend bool operator==(const D &a, const D &b) { return a.val() == b.val(); } friend int sum(const D &a, const D &b) { return a.val() + b.val(); } };
struct Im : Crtp<Im> { int v; Im(int x) : v(x) {} int val() const { return v; } };
template <class T> struct Wr : Crtp<Wr<T>> { T v; Wr(T x) : v(x) {} int val() const { return (int)v; } };
struct R { int *p; operator int *() const { return p; } }; struct RI { int i; operator int() const { return i; } };
struct Ar { int z; int operator->*(int k) { return z * k; } }; struct ArC { int z; Ar *operator->() { return nullptr; } };
class P { int a; public: int b; }; class PB : public P { public: int c; };
constexpr int four() { return 4; } struct S { enum class F { u = four() }; enum { w = four() + 2 }; }; template<int N> struct T { enum class G { u = N + four() }; enum { x = four() * N }; };
struct V { virtual V &operator+=(int) { ++n; return *this; } int n = 0; virtual ~V() {} }; struct V2 : V { V2 &operator+=(int k) override { n += k; return *this; } };
extern int decl; int decl = 3; namespace n { int m1 = 4; int &m2 = m1; } int o = 5; static int &so = o;
int main() { printf("%d %d %d\n", p::q::f(), m::g(), m::h());
  Im a(1), b(2), c(1); printf("%d %d %d\n", a == b, a == c, sum(a, b)); Wr<char> d('a'), e('b'); printf("%d %d %d\n", d == e, d == d, sum(d, e));
  int arr[] = {7, 8, 9}; R r{arr}; RI i{1}; printf("%d %d %d %d %d\n", *r, r[2], *(r + 1), r[i], r == arr); r[1] = 80; *r += 3; printf("%d %d\n", arr[1], arr[0]);
  Ar ar{6}; printf("%d\n", ar->*7);
  P p1{}; p1.b = 4; P p2{p1}; P p3 = {p1}; PB pb{}; pb.b = 8; pb.c = 9; PB pc{pb}; printf("%d %d %d %d %d\n", p2.b, p3.b, pc.b, pc.c, p1.b);
  printf("%d %d %d %d\n", (int)S::F::u, S::w, (int)T<3>::G::u, T<3>::x);
  V2 v; V &vr = v; vr += 5; (vr += 2) += 3; printf("%d\n", v.n);
  decltype((n::m1)) x = o; x = 6; decltype((::o)) y = n::m1; y = 9; decltype(::o) z = 1; printf("%d %d %d %d %d\n", o, n::m1, z, n::m2, so);
  int k = 0; for (int q = 0; q < 3; q++, k += (q, 2)) ; printf("%d\n", k); }
