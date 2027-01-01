// an aggregate template's name with braces as a value: the class that its guide, or C++20's aggregate deduction, gives
extern "C" int printf(const char *, ...);
template <class A, class B> struct P { A a; B b; };
template <class A, class B> P(A, B) -> P<A, B>;
template <class A, class B> struct Q { A a; B b; };
template <class A, class B> struct R { A a; B b; R(A x, B y) : a(x), b(y) {} };
int f(P<int, int> p) { return p.a * 10 + p.b; }
template <class T> int g(T t) { auto p = P{t, 2.5}; return p.b * 2 + sizeof p.a; }
int main() {
  auto p = P{1, "two"};
  P q{2, 3.5};
  P r(1, 2);
  P s = P{'a', 2};
  auto t = Q{4, 5};
  auto u = R{6, 7L};
  auto [a, b] = P{8, "nine"};
  printf("%d %s %.1f %d %c %d %d %d %d %s\n", p.a, p.b, q.b, r.b, s.a, s.b, t.a + t.b, (int)sizeof u.b, a, b);
  printf("%d %d %d\n", f(P{1, 2}), P{3, 4}.b, g(1L));
  return 0;
}
