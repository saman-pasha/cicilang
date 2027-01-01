extern "C" int printf(const char *, ...);
struct A { int v; A(int v) : v(v) {} explicit A(const char *s) : v(s[0]) {} };
struct B { int s; explicit B(int a, int b) : s(a * b) {} explicit B(double d) : s((int) d) {} B(int a, const char *b) : s(a + b[0]) {} };
struct C { A a; int k; };
struct X { explicit X() {} int n = 3; };
template <class T> struct Bx { T v; explicit(sizeof(T) > 4) Bx(T v) : v(v) {} };
int g(A a) { return a.v; } int g(double) { return -1; }
A r2() { return {3}; } B r3() { return {1, "a"}; } A r4() { return A{"b"}; }
int main() {
  A a1{"x"}, a2 = {4}, a3("y"); B b1{2, 3}, b2(2.5), b3 = {1, "c"}; A ar[2] = {{3}, A("z")}; C c = {{5}, 1}, d{A{"q"}, 2};
  Bx<int> i = {4}; Bx<long> l{5}; X x{}; a2 = {6}; a3 = A{"w"};
  printf("%d %d %d %d %d %d %d %d %d %d\n", a1.v, a2.v, a3.v, b1.s, b2.s, b3.s, ar[0].v, ar[1].v, c.a.v, d.a.v);
  printf("%d %ld %d %d %d %d %d\n", i.v, l.v, x.n, g({7}), r2().v, r3().s, r4().v);
}
