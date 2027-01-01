extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); } ~S() { printf("~%d ", v); } }; int ov(S &) { return 1; } int ov(const S &) { return 2; } int ov(S &&) { return 3; } S r(int x) { return S(x); }
int main(int c, char **) { S s(1); auto l = [](auto x) { return x; };
  printf("%d\n", ov(c ? [](S &x) { return x; }(s) : s)); printf("%d\n", ov(c ? l(s) : s)); printf("%d\n", ov(c ? s : l(s)));
  printf("%d\n", ov(c ? [](S &x) { return x; }(s) : r(3))); { S y = c ? [](S &x) { return x; }(s) : s; printf("y\n"); } }
