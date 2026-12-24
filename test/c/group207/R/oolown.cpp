extern "C" int printf(const char *, ...);
template <class T> struct Box { T v; };
template <class T, class U> struct S {
  typedef T ct; using tt = U; typedef ct vt; typedef Box<ct> bt; typedef S self;
  T v;
  int f(S<ct, tt> *p, vt q);
  int g(T q);
  int h(Box<ct> b, const vt &r, vt *w);
  int k(Box<T> b);
  int n(self &o, S *p);
  S(ct a, tt b);
};
template <class T, class U> int S<T, U>::f(S<T, U> *p, T q) { return p->g(q) + v; }
template <class T, class U> int S<T, U>::g(vt q) { return v + q; }
template <class T, class U> int S<T, U>::h(Box<T> b, const T &r, T *w) { return b.v + r + *w; }
template <class T, class U> int S<T, U>::k(bt b) { return b.v * 7; }
template <class T, class U> int S<T, U>::n(S<T, U> &o, S<T, U> *p) { return o.v * 100 + p->v; }
template <class T, class U> S<T, U>::S(T a, U b) : v(a + b) {}
int main() { S<int, char> s(1, 2); Box<int> b = {5}; int x = 9; printf("%d %d %d %d %d\n", s.f(&s, 4), s.g(5), s.h(b, 6, &x), s.k(b), s.n(s, &s)); S<long, short> t(4, 6); Box<long> c = {8}; printf("%d %d\n", t.k(c), t.f(&t, 1)); return 0; }
