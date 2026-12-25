#ifndef CCL
#define own
#define move(x) (x)
#endif
extern "C" int printf(const char *, ...);
inline void *operator new(unsigned long, void *p) noexcept { return p; }
struct C { int v; C(int v) : v(v) {} C(const C &o) : v(o.v) {} C(C &&o) noexcept : v(o.v) { o.v = -1; } C &operator=(C o) { v = o.v; return *this; } ~C() {} };
template <class T> struct rr { using type = T; }; template <class T> struct rr<T &> { using type = T; };
template <class T> constexpr typename rr<T>::type &&mv(T &&t) noexcept { return static_cast<typename rr<T>::type &&>(t); }
template <class T> T copy(const T &t) { return t; }
template <class T> T val(T t) { return t; }
template <class T> struct W { own T *p;
  W() : p(new T(1)) {} ~W() { delete p; }
  void g1() { T x(mv(p[0])); printf("%d %d\n", x.v, p[0].v); p[0] = x; }
  void g2() { auto y = p[0]; auto &r = p[0]; r.v += 4; decltype(auto) q = *p; const auto &k = p[0]; printf("%d %d %d\n", y.v, q.v, k.v); }
  void g3() { T a = copy(p[0]); T b = val(*p); printf("%d %d\n", a.v, b.v); } };
int main() {
  W<C> v; v.g1(); v.g2(); v.g3(); C x(3); x = mv(*v.p); printf("%d %d\n", x.v, v.p->v);
  auto l = [&](auto &&z) { return z.v; }; printf("%d\n", l(v.p[0]));
  return 0;
}
