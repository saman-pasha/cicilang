struct C { int z; int y[2]; mutable int m; void f() const; void g(); };
void take(int *); void tr(int &); void tc(const int *);
void C::f() const { take(&z); take(y); tc(&z); tc(y); tr(z); tr(y[0]); take(&m); tr(m); }
void C::g() { take(&z); take(y); tr(y[0]); }
int main() {
  C c = {}; const C &r = c; const C *p = &c;
  take(&r.z);
  take(r.y);
  take(&p->z);
  int *q = &r.z;
  int *q2 = r.y;
  q = &p->z;
  q = p->y;
  int &rr = p->z;
  int &r2 = r.y[1];
  take(&r.m); take(&c.z); take(c.y); int *q3 = &c.z; tc(&r.z); tc(r.y); const int *q4 = r.y;
  take(r.y + 1);
  return 0; }
