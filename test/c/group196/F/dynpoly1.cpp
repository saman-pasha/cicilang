struct B { int b; }; struct D : B { int d; }; struct V { virtual ~V(); }; struct W : V {}; struct N { int g(); }; struct O : N {};
void f(B *pb, D *pd, V *pv, W &w, N &n, B &b) {
  (void) dynamic_cast<D *>(pb);
  (void) dynamic_cast<B *>(pd);
  (void) dynamic_cast<W *>(pv);
  (void) dynamic_cast<O &>(n);
  (void) dynamic_cast<D &>(b);
  (void) dynamic_cast<const V &>(w);
}
