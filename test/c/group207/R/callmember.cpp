// A MEMBER OF A CALL'S RESULT is an lvalue where the function that the call chooses gives an lvalue reference, and an xvalue where not
// ([expr.ref]/6.2): templates, overloads and members, over a plain struct and over a class.
extern "C" int printf(const char *, ...);
struct P { double v; int n; int a[2]; };
template <class T> T &idr(T &x) { return x; } template <class T> T idv(T x) { return x; } template <class T> T &&idx(T &x) { return static_cast<T &&>(x); }
P &ov(P &p, int) { return p; } P ov(P &p, double) { return p; }
struct H { P p{2, 3, {4, 5}}; P &get() { return p; } P val() { return p; } template <class T> P &tg(T) { return p; } template <class T> P tv(T) { return p; } };
template <class T> decltype(auto) mem(T &&t) { return (static_cast<T &&>(t).v); }
template <class T> auto &&mem2(T &&t) { return static_cast<T &&>(t).v; }
int main() {
  P p{1.5, 2, {1, 2}}; H h;
  double &a = idr(p).v; double &b = idr<P>(p).v; double &c = ov(p, 1).v; double &d = h.get().v; double &e = h.tg(1).v; double &f = mem(p); double &g = mem2(p);
  a += 1; b += 1; c += 1; d += 1; e += 1; f += 1; g += 1; printf("%g %g\n", p.v, h.p.v);
  double &&i = idx(p).v;
  double &&k = idv(p).v;
  double &&l = ov(p, 1.0).v;
  double &&m = h.val().v;
  double &&n = h.tv(1).v;
  i += 1; k += 1; l += 1; m += 1; n += 1;
  printf("%g %g %g %g %g\n", i, k, l, m, n);
  return 0; }
