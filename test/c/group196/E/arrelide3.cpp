extern "C" int printf(const char *, ...);
struct M { int k, z; M(int i) : k(i), z(0) {} M(const M &o) : k(o.k + 100), z(1) {} ~M() { printf("~M%d ", k); } };
struct T { M m; int n; };
struct Q { int id; ~Q() { printf("~%d ", id); } int get() const { return id; } }; struct W { Q q; int z; }; struct X { int v; operator Q() const { return Q{v}; } operator int() const { return v * 2; } };
struct S { M m; int a[2][2]; int z; }; struct U { Q q[2][2]; const char *s; Q t[2]; };
struct D { const char *s; int n; ~D() {} }; struct V { int a, b; int sum() { return a + b; } };
template <class A> int f() { A v[2] = {1, 2, 3, 4}; return v[1].a + v[1].b; }
int main() {
  T ts[2] = {5, 6, 7, 8}; printf("%d %d %d\n", ts[1].m.k, ts[1].n, ts[0].n);
  Q q{9}; Q a[2] = {q, 4}; Q b[3] = {X{3}, Q{5}}; printf("%d %d %d %d\n", a[0].id, a[1].id, b[0].id, b[2].id);
  W w[] = {1, 2, 3, 4, Q{6}, 7}; printf("%d %d %d\n", (int)(sizeof w / sizeof *w), w[1].q.id, w[2].q.id);
  S s{1, 2, 3, 4, 5, 6}; printf("%d %d %d\n", s.a[1][0], s.a[1][1], s.z); U u{1, 2, 3, 4, "s", 5, 6}; printf("%d %s %d\n", u.q[1][0].id, u.s, u.t[1].id);
  D d[] = {"a", 1, "b", 2}; printf("%d %s %d\n", (int)(sizeof d / sizeof *d), d[1].s, d[1].n); V v[] = {1, 2, 3}; printf("%d %d\n", (int)(sizeof v / sizeof *v), v[1].sum());
  printf("%d\n", f<V>()); for (Q (&r)[2] : (Q[2][2]){{1, 2}, {3, 4}}) printf("%d ", r[1].id); auto l = [w] { return w[1].z; }; printf("%d\n", l());
  Q m[2][2] = {{1}, 3, 4}; printf("%d %d\n", m[0][1].id, m[1][1].id); W *p = new W[2]{1, 2, 3, 4}; printf("%d\n", p[1].z); delete[] p;
}
