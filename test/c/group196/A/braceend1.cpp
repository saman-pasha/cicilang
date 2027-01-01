// ... C++'s braced results, temporaries and objects, and a statement that a lambda's body ends, before a `}' and before the next line's word (1.6.218)
struct P { int a, b; };
P f1(int a) { return {a, a * 2} }
P f2(int a) { return P{a, 1} }
int f3() { P p{1, 2} }
auto f4(int n) { return [n](int k) { return n + k; } }
int f5(int n) { auto f = [n](int k) mutable -> int { return n + k; }
  return f(1); }
int f6(int n) { auto f = [](auto k) -> decltype(k) { return k; }
  f(2); return f(n); }
int f7(int n) { return [n] { return n; }() }
struct S { int a; int f() { auto l = [this] { return a; } } };
auto g0 = [](int k) { return k; }
int x0;
int main() { if (x0) { return 1; } return f3() }
