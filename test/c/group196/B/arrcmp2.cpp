int a[2], b[2];
struct S { int x[2], y[2]; bool m(S &o) { return x == y || x == o.x || a == x; } static int z[2]; bool n() { return z == a; } };
template <class T> bool f(T (&p)[2], T (&q)[2]) { return p == q; }
bool g() { int l[2], k[2]; const char s[] = "a"; return l == k || f(a, b) || s == s || +a == b || "a" == s; }
bool h(int (&p)[2], int (&q)[2]) { return p < q; }
int ar1[3], ar2[3];
int arrcmp(void) { return ar1 == ar2; }
int cc(void) { return ar1 < ar2; }
int ne(void) { return ar1 != ar2; }
int self(void) { return ar1 == ar1; }
int el(void) { return &ar1[0] == &ar2[0]; }
struct S2 { int a[2], b[2]; } s, t;
int mem(void) { return s.a == s.b; }
int mem2(struct S2 *p) { return p->a == p->b; }
int mem3(void) { return s.a == t.a; }
int f2(int x[2], int y[2]) { return x == y; }
