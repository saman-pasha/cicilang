struct B { int b; void m(); static void s(); };
struct P : private B {
  B *in() { return this; }
  friend B &fr(P &p);
  void g(P *q) { B *x = q; B &y = *q; }
};
B &fr(P &p) { return p; }
struct Q : protected B {
  B *in() { return this; }
};
struct Q2 : Q {
  B *in2() { return this; }
  B *in3(Q *q) { return q; }
};
class C : B { };
struct P2 : P { };
struct Dv : virtual private B {};
void take(B *b); void taker(B &b); void takev(B b); void takec(const B &b);
void f(P *p, Q *q, C *c, P2 *p2, Q2 *q2, P &pr, Dv *dv) {
  B *b1 = p;
  B *b2 = q;
  B *b3 = c;
  B *b4 = p2;
  B *b5 = q2;
  B &r = pr;
  const B &r2 = pr;
  b1 = p;
  take(p);
  taker(pr);
  takev(pr);
  takec(pr);
  b1 = static_cast<B *>(p);
  b1 = (B *)p;
  b1 = reinterpret_cast<B *>(p);
  P *d = static_cast<P *>(b1);
  P *e = (P *)b1;
  B cp = pr;
  B cp2(pr);
  b1 = dv;
  bool z = p == b1;
  b1 = true ? p : b1;
}
B *h(P *p) { return p; }
B h2(P *p) { return *p; }
int P::*pm = &P::b;
