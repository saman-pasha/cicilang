struct S {
  int a[2]; int q;
  int f() { return a == nullptr || &q == nullptr || (a ? 1 : 0); }
  static int s[2];
  int g() { return this->a == 0 || s == 0 || &S::s == 0; }
};
template <class T> int h(T *p) { return p->a == 0 || &p->q; }
int k(S &r) { return h(&r) || r.a == 0 || &r.q; }
