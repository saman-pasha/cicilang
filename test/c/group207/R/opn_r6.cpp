#include <new>
extern "C" int printf(const char *, ...);
struct V1 { int k, j; }; struct W1 { V1 v; int a[2]; };
int go1() { V1 *p = new V1[2]{1, 2, 3, 4}; printf("%d\n", p[1].k); delete[] p; V1 *q = new V1[]{1, 2, 3, 4}; printf("%d\n", q[1].k); delete[] q; W1 *w = new W1[3]{1, 2, 3, 4, 5, 6, {7, 8}}; printf("%d %d %d %d\n", w[0].a[1], w[1].v.j, w[1].a[0], w[2].v.j); delete[] w; int n = 3; V1 *r = new V1[n]{1, 2, {3, 4}, 5}; printf("%d %d %d\n", r[1].j, r[2].k, r[2].j); delete[] r; return 0; }
int go2() { int *p = new int[]{1, 2, 3}; printf("%d\n", p[2]); delete[] p; return 0; }
struct V3 { int k, j; };
int go3() { V3 *q = new V3[]{{1, 2}, {3, 4}}; printf("%d\n", q[1].k); delete[] q; return 0; }
struct V4 { int k, j; };
int go4() { V4 *q = new V4[]{1, 2, 3, 4}; printf("%d\n", q[1].k); delete[] q; return 0; }
struct V5 { int k, j; }; struct W5 { V5 v; int a[2]; };
int go5() { W5 *w = new W5[3]{1, 2, 3, 4, 5, 6, {7, 8}}; printf("%d %d %d %d\n", w[0].a[1], w[1].v.j, w[1].a[0], w[2].v.j); delete[] w; return 0; }
struct V6 { int k, j; };
int go6() { int n = 3; V6 *r = new V6[n]{1, 2, {3, 4}, 5}; printf("%d %d %d\n", r[1].j, r[2].k, r[2].j); delete[] r; return 0; }
int go7() { char (*c)[4] = new char[2][4]{"abc", "de"}; printf("%s %s\n", c[0], c[1]); delete[] c; return 0; }
int go8() { char *c = new char[4]{"abc"}; char *d = new char[]{"abcd"}; char *e = new char[8]("xyz"); printf("%s %s %s\n", c, d, e); delete[] c; delete[] d; delete[] e; return 0; }
int go9() { struct T9 { char s[4]; int i; }; T9 *t = new T9[2]{"ab", 1, "cd", 2}; printf("%s %d\n", t[1].s, t[1].i); delete[] t; return 0; }
int go10() { struct T10 { char s[4]; int i; }; T10 *t = new T10[2]{{"ab", 1}, {"cd", 2}}; T10 *u = new T10{"ab", 1}; printf("%s %d %s\n", t[1].s, t[1].i, u->s); delete[] t; delete u; return 0; }
struct V11 { int k, j; };
int go11() { V11 *q = new V11[](V11{1, 2}, V11{3, 4}); int *r = new int[](1, 2, 3); int *s = new int[3](4, 5); printf("%d %d %d\n", q[1].k, r[2], s[1] + s[2]); delete[] q; delete[] r; delete[] s; return 0; }
template <class T, class... As> T *mk12(As... as) { return new T[]{as...}; }
struct A12 { struct V12 { int k, j; }; static V12 *f() { return new V12[]{1, 2, 3, 4}; } };
struct C12 { int v; C12(int x) : v(x) { } ~C12() { printf("~%d ", v); } };
int go12() { int *p = mk12<int>(1, 2, 3); printf("%d\n", p[2]); delete[] p; A12::V12 *q = A12::f(); printf("%d\n", q[1].k); delete[] q; C12 *c = new C12[]{1, 2, 3}; printf("%d\n", c[2].v); delete[] c; C12 *d = new C12[]{{4}, C12(5)}; delete[] d; printf("\n"); return 0; }
int go13() { alignas(16) char b[64]; int *p = new (b) int[]{7, 8, 9}; printf("%d %d\n", p[0], p[2]); auto *q = new int[][2]{{1, 2}, {3, 4}, {5}}; printf("%d %d\n", q[1][1], q[2][1]); delete[] q; wchar_t *w = new wchar_t[]{L"xy"}; printf("%d\n", (int)w[1]); delete[] w; char (*c)[3] = new char[][3]{"ab", "c", {'d', 'e'}}; printf("%s %s %s\n", c[0], c[1], c[2]); delete[] c; return 0; }
int go14() { int n = 8; char *c = new char[n]{"abc"}; printf("%s\n", c); delete[] c; char *d = new char[6]{'a', 'b'}; printf("%s\n", d); delete[] d; const char *e = new const char[]{"hello"}; printf("%s\n", e); delete[] e; char *g = new char[]("paren"); printf("%s\n", g); delete[] g; return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
}
