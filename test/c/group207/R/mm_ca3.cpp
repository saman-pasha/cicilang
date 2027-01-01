#include <cstdio>
struct S { int s; S(int x) : s(x) { printf("c%d ", x); } S(const S &o) : s(o.s) { printf("C%d ", s); } S(S &&o) : s(o.s) { printf("M%d ", s); o.s = -1; } ~S() { printf("~%d ", s); } };
S mk(int x) { return S(x); }
S &id(S &x) { return x; }
void f(const S &x) { printf("cl%d ", x.s); } void f(S &&x) { printf("rr%d ", x.s); }
int main(int argc, char **) {
  bool c = argc == 1; S s(1); auto l = [](S &x) -> S & { return x; }; auto k = [&]() -> S & { return s; }; auto v = [](S &x) { return x; };
  { S a = c ? id(s) : mk(2); printf("%d\n", a.s); }
  { S a = c ? l(s) : mk(2); printf("%d\n", a.s); }
  { S a = c ? k() : mk(2); printf("%d\n", a.s); }
  { S a = c ? v(s) : mk(2); printf("%d\n", a.s); }
  { S a = c ? [](S &x) -> S & { return x; }(s) : mk(2); printf("%d\n", a.s); }
  { S a = c ? [&]() -> S & { return s; }() : mk(2); printf("%d\n", a.s); }
  f(c ? [](S &x) -> S & { return x; }(s) : mk(2)); printf("\n");
  f(c ? l(s) : mk(2)); printf("\n");
  f(c ? [](S &x) -> S && { return static_cast<S &&>(x); }(s) : mk(2)); printf("%d\n", s.s);
  printf("\nend "); }
