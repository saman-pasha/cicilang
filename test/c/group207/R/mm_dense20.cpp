#include <compare>
extern "C" int printf(const char *, ...);
typedef decltype(sizeof 0) size_t;
template <class T, T v> struct ic { static constexpr T value = v; using type = ic; constexpr operator T() const { return v; } };
using tt = ic<bool, true>; using ff = ic<bool, false>;
template <class A, class B> struct same : ff {}; template <class A> struct same<A, A> : tt {};
template <class T> struct rmref { using type = T; }; template <class T> struct rmref<T &> { using type = T; }; template <class T> struct rmref<T &&> { using type = T; };
template <class T> constexpr T &&fwd(typename rmref<T>::type &t) noexcept { return static_cast<T &&>(t); }
template <class T> constexpr typename rmref<T>::type &&mv(T &&t) noexcept { return static_cast<typename rmref<T>::type &&>(t); }
template <class...> using voidt = void;
template <class T, class = void> struct has_size : ff {}; template <class T> struct has_size<T, voidt<decltype(((T *)nullptr)->size())>> : tt {};
template <class T> auto pick(const T &t, int) -> decltype(t.size(), 1) { return 1; } template <class T> int pick(const T &, long) { return 2; }
template <class T, size_t N> struct Arr { T d[N]; constexpr T &operator[](size_t i) { return d[i]; } constexpr const T &operator[](size_t i) const { return d[i]; } constexpr size_t size() const { return N; } constexpr T *begin() { return d; } constexpr T *end() { return d + N; } constexpr const T *begin() const { return d; } constexpr const T *end() const { return d + N; } };
template <class T, class... U> Arr(T, U...) -> Arr<T, 1 + sizeof...(U)>;
template <class... T> constexpr auto sum(T... t) { return (t + ... + 0); }
template <class F, class... A> constexpr decltype(auto) call(F &&f, A &&...a) { return fwd<F>(f)(fwd<A>(a)...); }
struct Cnt { static inline int c = 0, m = 0, d = 0; int v; explicit Cnt(int v) : v(v) {} Cnt(const Cnt &o) : v(o.v) { ++c; } Cnt(Cnt &&o) noexcept : v(o.v) { o.v = -1; ++m; } Cnt &operator=(Cnt o) { v = o.v; return *this; } ~Cnt() { ++d; } };
#ifndef CCL
#define own
#define move(x) (x)
#define TIE
#else
#define TIE tie this
#endif
template <class T> class Vec { own T *p = nullptr; size_t n = 0, cap = 0; void grow() { size_t c = cap ? cap * 2 : 2; own T *q = static_cast<T *>(::operator new(c * sizeof(T))); for (size_t i = 0; i < n; i++) { ::new ((void *)(q + i)) T(mv(p[i])); p[i].~T(); } ::operator delete(p); p = move(q); cap = c; }
public: Vec() = default; Vec(const Vec &) = delete; ~Vec() { for (size_t i = n; i--;) p[i].~T(); ::operator delete(p); } template <class... A> T &emplace(A &&...a) TIE { if (n == cap) grow(); return *::new ((void *)(p + n++)) T(fwd<A>(a)...); } size_t size() const { return n; } T *begin() TIE { return p; } T *end() TIE { return p + n; } };
inline void *operator new(size_t, void *p) noexcept { return p; }
struct B { virtual ~B() {} virtual int f(int = 1) { return 1; } int g() { return f(); } }; struct D1 : virtual B { int f(int x) override { return 10 + x; } }; struct D2 : virtual B { int k = 7; }; struct E : D1, D2 { using D1::f; int f() { return f(k); } };
enum class Color : unsigned char { red, green = 5, blue }; constexpr Color operator|(Color a, Color b) { return Color((unsigned)a | (unsigned)b); }
struct Deg { double v; }; constexpr Deg operator""_deg(long double x) { return { double(x) }; } constexpr unsigned long long operator""_k(unsigned long long x) { return x * 1000; }
template <int N> struct Fib { static constexpr int v = Fib<N - 1>::v + Fib<N - 2>::v; }; template <> struct Fib<0> { static constexpr int v = 0; }; template <> struct Fib<1> { static constexpr int v = 1; };
template <class D> struct Shape { double area() const { return static_cast<const D *>(this)->a(); } }; struct Sq : Shape<Sq> { double s = 3; double a() const { return s * s; } };
struct Pt { int x, y; friend auto operator<=>(const Pt &, const Pt &) = default; }; 
constexpr int gcd(int a, int b) { while (b) { int t = a % b; a = b; b = t; } return a; }
template <template <class> class C, class T> struct Wrap { C<T> c; }; template <class T> struct Box { T t; };
int cnt; struct Guard { int id; Guard(int i) : id(i) { printf("+%d ", id); } ~Guard() { printf("-%d ", id); } };
int thrower(int n) { Guard g(n); if (n == 0) throw 42; return thrower(n - 1); }
union U { int i; float f; constexpr U(float x) : f(x) {} };
struct Conv { operator int() const { return 3; } explicit operator bool() const { return false; } operator const char *() const = delete; };
int over(int) { return 1; } int over(double) { return 2; } int over(const char *) { return 3; } int over(...) { return 4; } template <class T> int over(T *) { return 5; }
namespace a { inline namespace v1 { struct S {}; int adl(S) { return 9; } } }
int main() {
  Arr arr{ 3, 1, 2 }; int t = 0; for (auto &x : arr) t = t * 10 + ++x; printf("%d %zu %d %d\n", t, arr.size(), sum(1, 2, 3), sum());
  printf("%d %d %d %d\n", has_size<Arr<int, 2>>::value, has_size<int>::value, pick(arr, 0), pick(5, 0));
  { Vec<Cnt> v; for (int i = 0; i < 5; i++) v.emplace(i); int s = 0; for (auto &c : v) s += c.v; Cnt x = *v.begin(); x = mv(*(v.begin() + 1)); printf("%d %d %d %d\n", s, Cnt::c, Cnt::m, v.begin()[1].v); } printf("%d\n", Cnt::d);
  E e; B &b = e; printf("%d %d %d %d\n", b.f(), b.g(), e.f(), dynamic_cast<D2 *>(&b)->k);
  printf("%d %g %llu %d %g\n", (int)(Color::green | Color::blue), (1.5_deg).v, 3_k, (int)Fib<15>::v, Sq{}.area());
  static_assert(gcd(48, 36) == 12); static_assert(Pt{ 1, 2 } < Pt{ 1, 3 } && Pt{ 2, 0 } != Pt{ 0, 2 }); auto [px, py] = Pt{ 4, 5 }; printf("%d %d\n", px, py);
  Wrap<Box, int> w{ { 8 } }; printf("%d\n", w.c.t); try { thrower(2); } catch (int v) { printf("caught %d\n", v); }
  auto mk = [n = 0]() mutable { return ++n; }; mk(); printf("%d %d\n", mk(), call([](auto &&x, auto y) { return x + y; }, 2, 3.5) > 5);
  Conv c; int ci = c; printf("%d %d %d\n", ci, c ? 1 : 0, U(2.5f).f == 2.5f); int iv = 0; char ca[] = "z"; printf("%d %d %d %d %d %d %d\n", over('a'), over(1.f), over("s"), over(&iv), over(ca), over(a::S{}), adl(a::S{}));
  int m[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } }; int tot = 0; for (auto &r : m) for (int x : r) tot += x; printf("%d %zu\n", tot, sizeof(m) / sizeof(*m));
  int Pt::*mp = &Pt::y; int (B::*mf)(int) = &B::f; Pt p{ 1, 2 }; printf("%d %d\n", p.*mp, (b.*mf)(4)); const auto lam = []<class T>(T x) requires (sizeof(T) > 1) { return x * 2; }; printf("%d\n", lam(21));
  if (int q = gcd(10, 4); q > 1) printf("q%d\n", q); switch (auto k = Color::red; k) { case Color::red: printf("red\n"); [[fallthrough]]; default: break; }
  struct Loc { int v; Loc operator++(int) { Loc o = *this; ++v; return o; } int operator()(int x) const { return v * x; } } lo{ 3 }; lo++; printf("%d %d\n", lo(5), [&] { return lo.v; }());
  long double ld = 1.5L; auto r = true ? 1 : 2.5; static_assert(same<decltype(r), double>::value); printf("%Lg %g %d\n", ld, r, noexcept(mv(ld)));
}
