extern "C" int printf(const char *, ...);
int k(volatile int *) { return 1; } int k(const volatile int *) { return 2; } int k(int *) { return 3; } int k(const int *) { return 4; }
struct I { int x; int y[2]; }; struct S { int a; I in; I ar[2]; int &r; mutable int m; int fv() volatile { return k(&a) * 100 + k(&in.x) * 10 + k(in.y); } int fc() const volatile { return k(&a) * 100 + k(&ar[1].x) * 10 + k(&m); } };
template <class T> int t(T *) { return 0; } template <> int t(volatile int *) { return 1; } template <> int t(int *) { return 2; } template <> int t(const volatile int *) { return 3; }
int main() { int g = 0; volatile S v = { 1, { 2, { 3, 4 } }, {}, g, 5 }; const volatile S cv = { 1, { 2, { 3, 4 } }, {}, g, 5 }; volatile S *p = &v; const I ci = {}; I i = {};
  printf("%d%d%d%d%d%d\n", k(&v.a), k(&v.in.x), k(v.in.y), k(&v.ar[1].x), k(&v.ar[0].y[1]), k(&v.r)); printf("%d%d%d%d\n", k(&cv.a), k(&cv.in.x), k(cv.in.y), k(&cv.r)); printf("%d%d%d\n", k(&p->in.y[0]), k(&p->r), k(&ci.x)); printf("%d %d\n", v.fv(), cv.fc()); printf("%d%d%d%d\n", t(&v.a), t(&i.x), t(&cv.in.x), t(&v.r)); return 0; }
