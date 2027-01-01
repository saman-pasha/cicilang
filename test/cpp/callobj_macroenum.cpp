#include <cstdio>
struct S {
  enum E { print = 3 };
  int f() { return print("{}", 1); }
};
int main() { S s; return s.f(); }
