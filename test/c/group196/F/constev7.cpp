struct CE {
  static consteval int twice(int x) { return 2 * x; }
  consteval int get() const { return 1; }
};
consteval int sq(int x) {
  return x * x; }
template <class T> consteval T id(T x) { return x; }
int f1(int a) { int (*p)(int) = &CE::twice; return p(a); }
int f2(int a) { int (*p)(int) = CE::twice; return p(a); }
int f3(int a) { int (*p)(int) = sq; int (*q)(int) = &sq; return p(a) + q(a); }
int ap(int (*f)(int), int v) { return f(v); }
int f4() { return ap(sq, 3); }
int f5() { int (CE::*p)() const = &CE::get; CE c; return (c.*p)(); }
int (*gp)(int) = sq;
consteval int k(int x) { int (*p)(int) = sq; return p(x); }
int f6() { return k(3) + (&sq)(4); }
