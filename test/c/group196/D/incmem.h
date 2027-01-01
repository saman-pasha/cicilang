#pragma once
class Q;
struct B {
  int k;
  struct C { Q *q; } c;
  Q q;
  static Q s;
};
