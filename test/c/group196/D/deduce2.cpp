extern "C" int printf(const char *, ...);
template <class T> int a(T *p, T v) { return 1; }            int a(...) { return 0; }
template <class T> int b(T p, T v) { return 1; }             int b(...) { return 0; }
template <class T> int c(T &&p, T &&v) { return 1; }         int c(...) { return 0; }
template <class T, int N> int d(T (&p)[N], T (&q)[N]) { return 1; }   int d(...) { return 0; }
template <class T, class U> int e(T (*f)(U), U v) { return 1; }       int e(...) { return 0; }
template <class T, class U> struct P { T t; U u; };
template <class T, class U> int f(P<T, U> p, T v, U w) { return 1; }  int f(...) { return 0; }
template <class T> int g(P<T, T> p) { return 1; }            int g(...) { return 0; }
template <class T> int h(P<T, int> p, P<T, char> q) { return 1; }     int h(...) { return 0; }
template <class T> int i(const T &p, T &q) { return 1; }     int i(...) { return 0; }
template <class T, class R> int j(R T::*m, T *o) { return 1; }        int j(...) { return 0; }
template <class T> int k(const T *p, const T *q) { return 1; }        int k(...) { return 0; }
template <class T> int l(T p, T *q, const T &r) { return 1; }         int l(...) { return 0; }
enum E1 { x1 }; enum class E2 { y1 };
struct C { int q; long r; int m(int) { return 1; } }; struct D : C {};
int sq(int x) { return x * x; } long lsq(long x) { return x * x; }
typedef int word; typedef const int cword; using ptrw = word *;
int main() {
  int x = 1; const int y = 2; int m[3] = { 1, 2, 3 }, m2[4] = {}; const int n[3] = { 1, 2, 3 }; int *px = &x; const int *py = &y; C o; D r; const C co = { 3, 4 }; word w = 5; cword cw = 6; ptrw pw = &w;
  printf("a %d %d %d %d %d %d\n", a(0, 2), a(nullptr, 2), a(&w, x), a(&cw, 2), a(pw, 2), a(&o, r));
  printf("b %d %d %d %d %d %d %d %d %d\n", b(px, nullptr), b(px, 0), b(x1, 0), b(x1, x1), b(E2::y1, E2::y1), b(sq, sq), b(sq, lsq), b(w, cw), b(o, r));
  printf("c %d %d %d %d %d %d\n", c(x, x), c(x, 2), c(1, 2), c(x, y), c(1, 2.5), c(o, co));
  printf("d %d %d %d %d\n", d(m, m), d(m, m2), d(m, n), d("ab", "cd"));
  printf("e %d %d %d %d\n", e(sq, 2), e(sq, 2L), e(lsq, 2L), e(&sq, y));
  P<int, char> p1; P<int, int> p2; P<const int, char> p3{1, 2}; P<char, char> p4;
  printf("f %d %d %d %d\n", f(p1, 1, 'c'), f(p1, 1, 2), f(p3, 1, 'c'), f(p2, x, y));
  printf("g %d %d\n", g(p1), g(p2)); printf("h %d %d %d\n", h(p2, p1), h(p2, p4), h(p2, p3));
  printf("i %d %d %d %d\n", i(1, x), i(y, x), i(x, y), i(2.5, x)); printf("j %d %d %d\n", j(&C::q, &o), j(&C::q, &r), j(&C::r, &co));
  printf("k %d %d %d %d\n", k(px, py), k(py, py), k("a", "bcd"), k(m, n)); printf("l %d %d %d\n", l(1, &x, 2), l(y, &x, y), l(1, &y, 2));
  printf("o %d %d %d\n", b(o, C()), b(o.q, 2), b(co.q, co.r)); struct { int z; } q; const auto &rq = q; printf("q %d %d %d\n", b(q.z, 1), a(&rq.z, 1), a(&q.z, 1));
  int &rx = x; const int &ry = y; printf("r %d %d %d %d\n", b(rx, ry), a(&rx, 1), a(&ry, 1), i(rx, rx)); auto lam = [&](int t) { return a(&x, t) + a(&y, t) * 10; }; printf("%d\n", lam(3));
  return 0; }
