template <class T> struct Box { T v; Box(T x) : v(x) {} }; template <class T> void f(Box<T>, Box<T>) {} template <class T> void g(const Box<T> &, T *) {} template <class T> void h(Box<T> *) {} namespace n { template <class T> struct Q {}; template <class T> void k(Q<T>) {} } template <template <class> class C, class T> void m(C<T>) {} template <class... T> struct Tp {}; template <class... T> void p(Tp<T...>) {} template <class T> void r(Box<Box<T>>) {}
int main() {
  Box<int> i(1); Box<long> l(2); int x = 0; const Box<int> ci(3); Box<Box<int>> bb(i);
  f(i, l);
  g(i, i);
  g(ci, &x);
  h(&i);
  h(i);
  n::k(i);
  k(n::Q<int>());
  m(i);
  m(x);
  p(i);
  p(3);
  r(i);
  r(bb);
}
