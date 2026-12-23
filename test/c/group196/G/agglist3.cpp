// parentheses over an aggregate's member and base below C++20 (1.6.196)
struct S { int a, b; int f() const { return a; } };
struct P { int a, b; };
struct M { S m; M() : m(9, 8) {} };
struct B : S { B() : S(9, 8) {} };
struct N { int k; P m;
  N() : k(1),
        m(9, 8) {} };
struct O { S m; O() : m(9) {} };
int main() { return 0; }
