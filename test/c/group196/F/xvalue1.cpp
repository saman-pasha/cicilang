extern "C" int printf(const char *, ...);
struct T { int k; T(int x) : k(x) {} T(const T &o) : k(o.k) { printf("copy %d\n", k); } T(T &&o) : k(o.k) { o.k = -1; printf("move %d\n", k); } ~T() { printf("end %d\n", k); } T &operator=(const T &o) { k = o.k; printf("ca\n"); return *this; } T &operator=(T &&o) { k = o.k; o.k = -2; printf("ma\n"); return *this; } };
T g(4); T &&m() { return static_cast<T &&>(g); } T &l() { return g; }
void st() { static T s = m(); static T s2(m()); static T s3{m()}; static T s4 = l(); printf("%d %d %d %d\n", s.k, s2.k, s3.k, s4.k); }
T c1() { return (printf("c "), m()); }
int main() { st(); g.k = 5; T a[2] = { m(), T(8) }; printf("%d %d\n", a[0].k, g.k); g.k = 6; T b = (printf("x "), m()); printf("%d %d\n", b.k, g.k); g.k = 7; b = (printf("y "), m()); printf("%d %d\n", b.k, g.k);
  g.k = 9; T d = c1(); struct A { T t; int z; } q = { m(), 1 }; g.k = 10; T e(1 ? m() : m()); printf("%d %d %d\n", d.k, q.t.k, e.k); g.k = 11; T *n = new T(m()); printf("%d\n", n->k); delete n; T h[2] = { l(), m() }; printf("%d\n", h[1].k); }
