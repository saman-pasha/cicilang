extern "C" { extern void *_NSConcreteStackBlock[32], *_NSConcreteGlobalBlock[32]; void *_NSConcreteStackBlock[32]; void *_NSConcreteGlobalBlock[32];
void _Block_object_assign(void *d, const void *s, const int f) { *(const void **)d = s; (void)f; }
void _Block_object_dispose(const void *p, int f) { (void)f; (void)p; } }
extern "C" int printf(const char *, ...);
int f(void) { int (^b)(int) = ^(int x) { return x + 1; }; return b(2); }
typedef void (^V)(int);
struct S { int a; int get(int k) { int (^b)(void) = ^{ return k * 2; }; return b(); } S(int (^g)(void)) : a(0) { a = g(); } };
static void each(const int *p, int n, V v) { for (int i = 0; i < n; i++) v(p[i]); }
int glob = 4;
int main() {
  int k = 3;
  int (^b)(int) = ^(int x) { return x + k + glob; };
  printf("%d %d\n", b(1), f());
  __block int sum = 0;
  int a[3] = {1, 2, 3};
  each(a, 3, ^(int x) { sum += x; });
  printf("%d\n", sum);
  S s(^{ return k + 1; });
  printf("%d %d\n", s.get(5), s.a);
  bool t = b != nullptr;
  b = nullptr;
  printf("%d %d\n", t, b == nullptr);
  auto c = ^(double d) { return d * 2; };
  printf("%g\n", c(1.5));
}
