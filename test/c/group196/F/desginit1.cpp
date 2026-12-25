// designated lists at each place that takes one: a new-expression, an array new, a base's braces, a member's initializer, a temporary's nested list
extern "C" int printf(const char *, ...);
struct K { int v; K(int x) : v(x) { printf("k%d ", x); } K(const K &o) : v(o.v) { printf("kc%d ", v); } K(K &&o) : v(o.v) { o.v = -1; printf("km%d ", v); } ~K() { printf("~k%d ", v); } };
struct T { int a; int b = 7; };
struct Z { int v = 9; Z() = default; Z(int a, int b) : v(a * b) {} };
struct C { T t; Z z = Z(); int m = 2; };
struct B { K k; };
struct D : T { int q = 3; };
struct E : T { int q; };
struct A { char c = 66; int m[2]; };
struct AA { A a; };
struct H1 { B a; H1() : a{.k = K(5)} {} };
struct H2 { B a = {.k = K{6}}; int z; H2(int q) : z(q) {} };
struct G { B b[2] = {{.k = K(8)}, {9}}; B c = B{.k = mk(1)}; static K mk(int k) { return k; } };
int f(AA a) { return a.a.m[0]; }
AA g() { return {{.m = {3, 4}}}; }
int main() {
  T *p = new T{.a = 3}; C *q = new C{.t = {1}, .z = {}}; T *r = new T[3]{{.b = 4}, {5}}; int (*m)[2] = new int[2][2]{{1, 2}, {[1] = 4}};
  printf("%d%d %d%d%d %d%d%d%d %d%d\n", p->a, p->b, q->t.b, q->z.v, q->m, r[0].a, r[0].b, r[1].b, r[2].b, m[0][1], m[1][1]);
  delete p; delete q; delete[] r; delete[] m;
  B *n = new B{.k = K(4)}; delete n; B *o = new B[2]{{.k = K(1)}, {.k = 2}}; delete[] o; printf("\n");
  D x{{.a = 5, .b = 6}}; E y = {{.b = 6}, 8}; E z[2] = {{{.b = 1}, 2}, {{.a = 3}}};
  printf("%d%d%d %d%d %d%d %d\n", x.a, x.b, x.q, y.b, y.q, z[0].q, z[1].a, E{{.b = 4}}.b);
  { H1 h; H2 i(3); G j; printf("%d %d %d %d\n", h.a.k.v, i.a.k.v, j.b[0].k.v, j.c.k.v); }
  printf("\n%d %d %d %d\n", AA{{.c = 1, .m = {3, 4}}}.a.m[1], f({{.c = 1, .m = {5, 4}}}), f({{1, {2, 3}}}), g().a.m[1]);
  return 0;
}
