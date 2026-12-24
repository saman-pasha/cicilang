#define INIT(x) x
struct K { int v; K(); K(int); ~K(); K(const K &); K(K &&); int get() const; K &operator=(const K &); operator int() const; };
namespace std { template <class T> T &&move(T &t) { return static_cast<T &&>(t); } }
struct A {
  const int c;
  K a, b;
  int d = c, e{d}, f[2] = {e, 1};
  A(const A &o) : c(o.c), a(o.a), b(a), d(o.d) {}
  A(A &&o) : c(o.c), a(static_cast<K &&>(o.a)), b(o.b.v) {}
  A(K k)
    : c(k),
      a(b),
      b(static_cast<K &&>(a)),
      d(INIT(e)),
      e([](int z) { return z; }(d)) {}
  A(int c) : c(c), a(c), b(this->c), d(c), e(c ? d : 0) { d = e; }
  A(long) try : c(f[0]), a(1) { } catch (...) { }
  A(char) : c(sizeof(d)), a(noexcept(d) ? 1 : 0) {}
};
class P { int x; protected: int y; public: P() : x(y), y(0) {} int g() { return x + y; } };
struct V { virtual ~V(); V(int); V(); }; struct Q : V, virtual K { int m; Q() : V(m), m(1) {} Q(int) : K(m) { m = 2; } };
struct Vol { volatile int a; bool b : 1; bool c : 3; Vol() : a(b), b(c), c(a) {} };
struct Fn { int (*f)(int); int r; Fn(int (*g)(int)) : f(g), r(f(2)) {} Fn() : f(0), r(h()) {} int h() { return r; } };
struct Arr { int a[3]; int s; Arr() : a{1, a[0], s}, s(a[1]) {} };
struct Nest { struct In { int z; In() : z(z) {} } in; int o; Nest() : o(in.z) {} };
