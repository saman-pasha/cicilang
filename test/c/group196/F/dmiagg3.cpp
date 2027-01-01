extern "C" int printf(const char *, ...);
struct S { int v; S() : v(77) { printf("+ "); } S(int x) : v(x) { printf("+%d ", x); } S(const S &o) : v(o.v) { printf("c%d ", v); } ~S() { printf("-%d ", v); } };
struct T { S a[3]; int k; };
struct A { int a = 1; int b = a + 1; };
struct U { A q[3]; int m[4]; A w[2][2]; };
struct V { S s; U u; T t; V() : s(4), u{{{5}}, {1, 2}, {{{6}}}}, t{{S(8)}, 2} {} };
T gt{{1}, 5}; U gu{{{7}}};
int main() { { T t{{S(1)}, 3}; printf("%d %d | ", t.a[2].v, t.k); } printf("\n"); U u{{{2}}, {3}, {{{4}}}}; printf("%d %d %d %d %d %d %d\n", u.q[0].b, u.q[1].b, u.q[2].b, u.m[3], u.w[0][0].b, u.w[0][1].b, u.w[1][1].b);
  { V v; printf("%d %d %d %d %d %d | ", v.u.q[0].b, v.u.q[2].b, v.u.m[1], v.u.w[0][0].b, v.u.w[1][0].b, v.t.a[1].v); } printf("\n"); printf("%d %d %d %d\n", gt.a[1].v, gt.k, gu.q[0].b, gu.q[2].b); }
