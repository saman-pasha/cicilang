// the format macros over a class's data members in its members' bodies (1.6.73)
#include <cstdio>
struct P { int x = 1, y = 2; };
struct A {
  int n = 3; const char *s = "hi"; P p; double d[2] = {1.5, 2.5};
  void show() const;                                  // defined out of the class, below
  void here() { println("{} {} {}", n, s, this->n * 2); }
  void sum() const { int k = n; println("{} {}", k, n + 1); }
};
void A::show() const { println("{} {} {} {}", n, s, p, d[1]); }
struct B : A { long m = 9; void go() { println("{} {}", m, n); } };   // a base's member too
int main() { A a; a.show(); a.here(); a.sum(); B b; b.go(); return 0; }
