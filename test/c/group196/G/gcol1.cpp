// `-g' in C++: the places of what the desugaring writes, clang++'s (the set of the line table's rows, line 0 aside): a member
// function's call at the member's name, an operator's at the operator, a constructor's at the object's or at the class's name, a
// destructor's at the brace that ends the scope, a handler's at the braces about it, a closure's body at its own lines.
int g(int);
struct S {
  int a, b;
  S(int x) : a(g(x)), b(3) {
    g(1);
  }
  ~S() { g(a); }
  int m(int k) { return g(a) + k; }
  int n() { return m(1) + g(b); }
  static int st(int v) { return g(v); }
  int operator[](int i) const { return a + i; }
  int operator()(int i) const { return a + i; }
  operator int() const { return g(a); }
  int operator+(const S &o) const { return a + o.b; }
};
namespace N { int h(int); template <class T> T id(T x) { return x; } }
int calls(int a, S *p, S &r) {
  S s(a), u{a + 1}, w = 3;
  a += s.m(3);
  a -= p->m(g(4));
  a += r.m(5) + p->n();
  a = S::st(a);
  a = N::h(6) + N::id(7);
  a += (s + u) * 2;
  a += s[2];
  a += s(8);
  a += s;
  S *q = new S(10);
  for (int i = g(0); i < s.m(i); i++) a -= s.m(i);
  if (g(1) > 2) { S t(a + 1); a += t.m(3); }
  while (g(2)) { S t(12); a++; }
  a = g(1) ? static_cast<int>(2.5 * a) : int(q->a);
  switch (g(1)) { case 1: a = g(2); break; default: a = g(3); }
  delete q;
  return s.m(13);
}
int handlers(int a) {
  auto l = [&](int k) {
    int z = g(k);
    return a + z;
  };
  try {
    a = l(4);
    if (a) throw 5;
  } catch (int e) {
    a = g(e);
  }
  return a;
}
