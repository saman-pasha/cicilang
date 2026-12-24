extern "C" int printf(const char *, ...);
struct A { int a = 1; int b = a + 1; };
struct G { int v[4] = {1, 2}; char s[6] = "hey"; double d = 1 / 2; int n = v[1] + 5; };
struct I { G g; A q[2]; int z = q[1].b; };
A ga{}, gb; const A gc{3}; constexpr A gd{4}; static_assert(gd.b == 5); I gi{}, gj{{{9}}, {{8}}}; int nx() { return 3; } A ge{nx()}, gf[2] = {{nx()}};
struct C2 { A x{6}; A y = {7}; I i; C2() {} C2(int k) : x{k}, y({k + 1}) {} };
int main() { A *p = new A[3]{{5}}, *q = new A[2], *r = new A[2](), *s = new A(); printf("%d %d %d %d %d %d\n", p[0].b, p[1].b, p[2].a, q[1].b, r[1].b, s->b); delete[] p; delete[] q; delete[] r; delete s;
  printf("%d %d %d %d %d %d %d\n", ga.b, gb.b, gc.b, gd.b, ge.b, gf[0].b, gf[1].b); printf("%d %d %d %d %d %d %d\n", gi.g.v[1], gi.g.n, gi.z, gj.g.v[0], gj.g.n, gj.q[0].b, gj.z);
  C2 c, d(8); printf("%d %d %d %d %d\n", c.x.b, c.y.b, c.i.z, d.x.b, d.y.b); auto f = [](A a) { return a.b; }; printf("%d %d %d\n", f({9}), f(A{10}), f({})); A arr[3] = {{1}, {2, 3}}; printf("%d %d %d\n", arr[0].b, arr[1].b, arr[2].b); }
