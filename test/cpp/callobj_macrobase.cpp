#include <cstdio>
struct A { int print = 4; };
struct S : A {
  int f() { return print("{}", 1); }
};
int main() { S s; return s.f(); }
