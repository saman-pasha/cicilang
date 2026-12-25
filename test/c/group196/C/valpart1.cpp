// 1.6.214: a member of a class's value is no place, and has no address: of a call, a cast, a comma, a conditional, a lambda's call
struct Q { int i; }; struct P { int v; int a[2]; Q q; void m(); int *p; int b : 3; int (&r)[2]; void (*f)(); const int c; }; P pv(); P &gr(); extern P gp; const P cp(); template <class T> void tf(T t) { int *a = &T(t).v; int *b = &t.v; } struct M { P p; P f() const; void g() { int *a = &p.v; int *b = &f().v; int *c = &this->f().a[0]; } void h() const { const int *a = &p.v; auto l = [this] { return &f().v; }; } };
int main() {
  int *a = &pv().v;
  Q *c = &pv().q;
  int *d = &pv().a[1];
  int *e = &pv().p[1];
  int (*g)[2] = &pv().r;
  int *h = &pv().q.i;
  const int *k = &cp().v;
  const int *l = &cp().c;
  int *m = &static_cast<P>(gp).v;
  int *n = &P(gp).v;
  int *o = &static_cast<P &>(gp).v;
  int *q = &static_cast<P &&>(gp).v;
  int **r = &pv().p;
  void (**s)() = &pv().f;
  tf(gp);
  int *y = &static_cast<P &&>(gp).a[1];
}
