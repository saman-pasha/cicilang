extern "C" int printf(const char *, ...);
template <class T> int a(T *p, T v) { return 1; }            int a(...) { return 0; }
template <class T> int b(T p, T v) { return 1; }             int b(...) { return 0; }
template <class T> int c(T *p, T *v) { return 1; }           int c(...) { return 0; }
template <class T> int d(const T *p, T v) { return 1; }      int d(...) { return 0; }
template <class T> int e(T &p, T v) { return 1; }            int e(...) { return 0; }
template <class T> int f(T v, T &p) { return 1; }            int f(...) { return 0; }
template <class T> int g(T v, T *p) { return 1; }            int g(...) { return 0; }
template <class T> int h(const T &p, const T &v) { return 1; }  int h(...) { return 0; }
template <class T, int N> int i(T (&p)[N], T v) { return 1; }   int i(...) { return 0; }
template <class T> struct W { T *t; };
template <class T> int j(W<T> p, T v) { return 1; }          int j(...) { return 0; }
template <class T> int k(T **p, T *v) { return 1; }          int k(...) { return 0; }
template <class T> int l(T (*p)(T), T v) { return 1; }       int l(...) { return 0; }
struct C { int q; }; struct D : C {};
int sq(int x) { return x * x; }
int main() {
  int x = 1; const int y = 2; long z = 3; int m[3] = { 1, 2, 3 }; const int n[3] = { 1, 2, 3 }; const char *s = "a"; char t[2] = "b"; int *px = &x; const int *py = &y; int *const pc = &x; C o; D r; const C co = { 3 }; unsigned u = 4; char ch = 'c';
  printf("a %d %d %d %d %d %d %d\n", a(&x, 2), a(&y, 2), a(&x, y), a(&y, y), a(&x, 2.5), a(&z, 2), a(m, x));
  printf("b %d %d %d %d %d %d %d %d %d\n", b(1, 2), b(1, 2.5), b(x, y), b(px, py), b(px, pc), b(&x, m), b(s, t), b(x, u), b(ch, x));
  printf("c %d %d %d %d %d\n", c(&x, &y), c(&x, m), c(n, &y), c(px, pc), c(s, "x"));
  printf("d %d %d %d %d %d\n", d(&x, 2), d(&y, 2), d(&y, y), d(s, 'c'), d(s, 1));
  printf("e %d %d %d %d %d\n", e(x, 2), e(y, 2), e(y, x), e(z, 2), e(px, py));
  printf("f %d %d %d %d\n", f(2, x), f(2, y), f(2, z), f(py, px));
  printf("g %d %d %d %d\n", g(2, &x), g(2, &y), g('c', s), g('c', t));
  printf("h %d %d %d %d %d\n", h(1, 2), h(1, 2.5), h(x, y), h(px, py), h("ab", "cd"));
  printf("i %d %d %d %d\n", i(m, 2), i(n, 2), i(m, 2L), i(t, 'c'));
  W<int> w; W<const int> v; printf("j %d %d %d\n", j(w, 2), j(v, 2), j(w, 2L));
  printf("k %d %d %d\n", k(&px, px), k(&py, px), k(&py, py));
  printf("l %d %d\n", l(sq, 2), l(sq, 2L));
  printf("o %d %d %d %d %d\n", b(o, o), a(&o, o), a(&co, o), c(&o, &co), a(&co, co));
  return 0; }
