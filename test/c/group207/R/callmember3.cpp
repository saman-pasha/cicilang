// ... and what neither binds: an lvalue's member for an rvalue reference, an xvalue's for an lvalue reference.
struct P { double v; int n; };
template <class T> T &idr(T &x) { return x; }
template <class T> T idv(T x) { return x; }
P &ov(P &p, int) { return p; }
P ov(P &p, double) { return p; }
int main() {
  P p{1.5, 2};
  double &&a = idr<P>(p).v;
  double &&b = ov(p, 1).v;
  double &c = idv(p).v;
  double &d = ov(p, 1.0).v;
  return 0;
}
