extern "C" int printf(const char *, ...);
struct T { int a; T(int v) : a(v) { printf("c%d ", a); } T(const T &o) : a(o.a + 1000) { printf("k%d ", a); } T(T &&o) : a(o.a + 2000) { o.a = 0; printf("m%d ", a); } ~T() { printf("d%d ", a); } T &add(int k) { a += k; return *this; } };
struct Config { int v; static Config &self() { static Config c = { 3 }; return c; } }; typedef Config Conf; struct Sh { enum Kind { A, B }; typedef int type; }; typedef Sh::Kind Other; template <class X> struct Box { X v; }; typedef Box<int> IntBox;
namespace app { int &count() { static int c = 3; return c; } T &all() { static T t(1); return t; } T &&moved() { static T t(2); return static_cast<T &&>(t); } const T &seen() { static T t(3); return t; } T made(int v) { return T(v); }
  int (&arr())[3] { static int a[3] = { 1, 2, 3 }; return a; } Config conf() { return { 7 }; } int one(const Conf &c, int k = 4); int one(const Config &c, int k) { return c.v + k; } int two(Other); int two(Sh::Kind k) { return k + 2; } int three(const IntBox &, IntBox &&); int three(const Box<int> &c, Box<int> &&d) { return c.v * 3 + d.v; } }
namespace out { inline namespace v2 { int f(int a) { return a + 2; } int f(int a, int b) { return a + b; } } } namespace al = out;
enum E { E0, E1 }; namespace op { template <class X, class = typename X::type> int h(X a) { return 1; } int h(int a) { return a + 40; } template <class X> typename X::type r(X a) { return 1; } int r(int a) { return a + 60; } template <class X> struct W { X v; }; template <class X> int b(W<X> a) { return 1; } int b(int a) { return a + 50; } }
int inc(int a) { return a + 1; } typedef int (*Fn)(int); extern "C" Fn pick(int a) { return inc; } template <class X> X pick(X a, X b) { return a; }
extern "C" long at(long p) { return p; } template <class X> X at(X a, X b) { return b; }
int &k() { static int n = 5; return n; } namespace del { int g(int a) { return a + 1; } int g(double) = delete; }
int main() {
  int &count = app::count(); count = 6; auto &arr = app::arr(); arr[1] = 9; int &k = ::k(); k++; Config &self = Config::self(); self.v = 4; printf("%d %d %d %d\n", app::count(), app::arr()[1], ::k(), Config::self().v);
  { auto &all = app::all(); all.a++; printf("%d\n", app::all().a); } { T all = app::all(); printf("%d\n", all.a); } { T all(app::all()), b = all; printf("%d %d\n", all.a, b.a); } { auto &&all = app::all().add(1); all.a++; printf("%d\n", app::all().a); }
  { T moved = app::moved(); printf("%d\n", moved.a); } { auto &&moved = app::moved(); moved.a++; printf("%d\n", app::moved().a); } { const T &seen = app::seen(); printf("%d\n", seen.a); } { auto seen = app::seen(); printf("%d\n", seen.a); }
  { T made = app::made(8); printf("%d\n", made.a); } { const T &made = app::made(9); printf("%d\n", made.a); } { int made = app::made(10).a; printf("%d\n", made); } { Config conf = app::conf(); int one = app::one(conf); int two = app::two(Sh::B), three = app::three({ 7 }, { 2 }); printf("%d %d %d %d\n", conf.v, one, two, three); }
  { int h = op::h(E1); int b = op::b(h), r = op::r(E1); printf("%d %d %d\n", h, b, r); }
  { Fn pick = ::pick(3); long at = ::at((long) &at); printf("%d %d\n", pick(4), at == (long) &at); { long at = ::at(5L, 6L); int pick = ::pick(7, 8); printf("%ld %d\n", at, pick); } }
  { int f = out::f(1); int g = del::g(f); printf("%d %d\n", f, g); } { int f = al::f(1, 2) + out::v2::f(3); printf("%d\n", f); }
}
