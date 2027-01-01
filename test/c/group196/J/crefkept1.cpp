// the references to const that a number, a pointer and an array bind through an implicit conversion
extern "C" int printf(const char *, ...);
enum E { e1 = 3 }; enum class F { f1 = 4 }; struct S { int a; }; struct D : S { int b; };
int fi(const int &a) { return a; } double fd(const double &a) { return a; } bool fb(const bool &b) { return b; } int fr(int &&a) { return a; }
int fp(const int *const &p) { return p ? *p : -1; } int fv(const void *const &p) { return p != nullptr; } int fs(const S *const &s) { return s->a; } int fc(const char *const &c) { return c[0]; }
int fe(const E &e) { return e; } int ff(const F &f) { return (int)f; } int g(int x) { return x + 1; } int fn(int (*const &f)(int)) { return f(6); } int fa(const int (&a)[2]) { return a[1]; }
struct O { O(const int &x) : v(x) { } O(const char *const &s) : v(s[0]) { } int v; int m(const long &l) { return (int)l; } O &operator=(const double &d) { v = (int)d; return *this; } int operator[](const char *const &s) { return s[1]; } };
template<class T> T tf(const T &a, const int &b) { return a + b; }
int main() {
  int i = 7; int arr[2] = { 8, 9 }; int *p = &i; D d; d.a = 5; const int ci = 1; char ch = 'c'; long l = 12; int *np = 0;
  printf("%d %d %d %d %d\n", fi(i), fi(2.9), fi(ch), fi(e1), fi(true));
  printf("%g %g %d %d %d\n", fd(3), fd(ci), fb(p), fb(np), fb("a"));
  printf("%d %d %d\n", fr(3.7), fr('a'), fr(e1));
  printf("%d %d %d %d %d\n", fp(p), fp(arr), fp(nullptr), fp(0), fp(&ci));
  printf("%d %d %d %d %d\n", fv(p), fv("x"), fv(0), fs(&d), fc("q"));
  printf("%d %d %d %d %d\n", fe(e1), ff(F::f1), fn(g), fn(&g), fa(arr));
  O o(3); O o2 = "z"; O o3('b'); O o4 = 2.5; printf("%d %d %d %d %d\n", o.v, o2.v, o3.v, o4.v, o.m(i));
  o = 6; printf("%d ", o.v); o = 'd'; printf("%d %d\n", o.v, o["mn"]);
  const int &r1 = 2.5; const long &r2 = i; const bool &r3 = p; int *const &r4 = arr; const char *const &r5 = "hey"; int &&r6 = 4.5; const void *const &r7 = p; const double &r8 = ch; const S *const &r9 = &d; const E &ra = e1;
  printf("%d %ld %d %d %s %d %d %g %d %d\n", r1, r2, r3, *r4, r5, r6, r7 == p, r8, r9->a, ra);
  printf("%d %g %ld\n", tf(1, 2), tf(1.5, 2.9), tf(l, 'a'));
}
