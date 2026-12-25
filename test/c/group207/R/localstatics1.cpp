// a local class names its function's statics in its initializers, and its function's names in an unevaluated operand (1.6.218)
extern "C" int printf(const char *, ...);
int twice(int n) {
  static int calls = 10; const int kc = 7; double d = 1.5; (void) d;
  struct C { int a = ++calls; int b = kc; double e = sizeof(d); int &r = calls; C() {} C(int x) : a(x + calls), b(sizeof d + x) {} };
  C x; C y(n); y.r++; return x.a * 1000 + x.b * 100 + y.a + y.b + (int) x.e;
}
int main() {
  static int st = 4; int loc[3] = {1, 2, 3}; static int arr[2] = {5, 6}; static const char *names[] = {"a", "bc"};
  struct A0 { int a = st; int b = sizeof(loc); int c = arr[1]; const char *s = names[1]; int get() { return sizeof(loc) + sizeof loc[0]; } int g2(int n = sizeof(loc)) { return n; } }; A0 y; A0 z{}; A0 w{1, 2}; printf("%d %d %d %s %d %d %d %d %d\n", y.a, y.b, y.c, y.s, y.get(), y.g2(), z.a, w.b, w.c);
  auto f = [] { struct A { int a = st; int b = sizeof(loc); int c = sizeof loc[0]; }; A x; return x.a + x.b * 100 + x.c; };
  printf("%d\n", f());
  auto g = [] { struct B { int a; decltype(st) q; B() : a(st + 1), q(++st) {} int get() { return st + a + q; } }; B x; return x.get(); };
  printf("%d %d\n", g(), st);
  printf("%d", twice(3)); printf(" %d\n", twice(3));
}
