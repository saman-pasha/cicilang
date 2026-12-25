// 1.6.214: ... in more operations
typedef struct { int a; } T; typedef struct {
  int a; } U; typedef enum { e1, e2 } E; typedef union { int i; float f; } V; namespace n { typedef struct { int q; } W; typedef enum { z1 } Z; }
int f(T); void g(E); void h(T *); struct S { T t; U u; }; template <class X> struct B {}; int k(const T &, E);
void m() { f(3); T t = 5; U u = t; g(1); E e = 3; h(&u); t.nope = 1; V v = t; u = t; t + 1; !t; n::W w = t; w.nope = 2; e = t; T *p = &u; if (t) {} e.x = 1; }
void m2(T t, U u, V v, S s) { (void) (t == u); int k1 = t; T bad{1, 2}; E e3 = v; s.t = s.u; B<T> b = B<U>(); n::Z z = e1; f(s); k(t, n::z1); (int) t; T *q = (T *) &u; q = &s; T &r2 = u; n::W *wp = &t; auto x = t * u; }
