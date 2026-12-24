struct B { int b; };
struct R1 : B {}; struct R2 : B {};
struct RR : R1, R2 {};
struct V1 : virtual B {}; struct V2 : virtual B {}; struct VV : V1, V2 {};
struct D3 : R1, B {};
void take(B *b); void taker(B &b);
void f(RR *p, VV *v, RR &r) {
  B *b1 = p;
  B *b2 = v;
  B &br = r;
  take(p);
  taker(r);
  b1 = static_cast<B *>(p);
  RR *d = static_cast<RR *>(b1);
  p->b = 1;
  v->b = 1;
  p->R1::b = 2;
  R1 *r1 = p;
}
B *h(RR *p) { return p; }
