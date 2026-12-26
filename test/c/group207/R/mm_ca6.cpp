#include <cstdio>
struct S { int s; S(int x) : s(x) {} ~S() {} };
int main(int argc, char **) {
  bool c = argc == 1; S s(1); int i = 1;
  { S &u = c ? [&]() -> S & { return s; }() : s; u.s = 7; printf("%d ", s.s); }
  { auto &u = c ? [&]() -> S & { return s; }() : s; u.s = 8; printf("%d ", s.s); }
  { auto &u = c ? s : [&]() -> S & { return s; }(); u.s = 9; printf("%d ", s.s); }
  { int &u = c ? [&]() -> int & { return i; }() : i; u = 7; printf("%d ", i); }
  (c ? [&]() -> S & { return s; }() : s).s = 10; printf("%d ", s.s);
  { S &u = c ? [&]() -> S & { return s; }() : [&]() -> S & { return s; }(); u.s = 12; printf("%d ", s.s); }
  (c ? [&]() -> int & { return i; }() : i) = 11; printf("%d ", i);
}
