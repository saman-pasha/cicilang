// an array for a reference to a pointer: the reference binds a temporary pointer, not the array's bytes
extern "C" int printf(const char *, ...); extern "C" unsigned long strlen(const char *);
template <class T> struct V { T d[8]; int n = 0; void push(const T &x) { d[n++] = x; } void push(T &&x) { d[n++] = static_cast<T &&>(x); } template <class U> void emp(U &&u) { d[n++] = u; } };
struct S { char nm[4]; int a[3]; };
static void f(const char *const &r) { printf("f %s\n", r); }
static void k(int *const &r) { printf("k %d\n", r[1]); }
static void m(const char *&&r) { printf("m %s\n", r); r = "z"; }
struct H { const char *const &q; const char *o; H(const char *const &x) : q(x), o(q) {} };
static const char gb[] = "glob"; static char rows[2][4] = {"r0", "r1"};
static const char *const &pick(const char *const &a, const char *const &b) { return a[0] < b[0] ? a : b; }
int main() {
  char b[4] = "ab"; const char *const &r = b; printf("%s\n", r); const char *&&q = b; printf("%s\n", q); q = "new"; printf("%s %s\n", q, b);
  S s = {"nm", {1, 2, 3}}; S *p = &s; f(s.nm); f(p->nm); f(gb); f(rows[1]); f("lit"); f(b[0] ? "x" : "yy"); f(b[0] ? b : gb); { const char *cp = "cp"; f(b[0] ? b : cp); f(b[0] ? cp : gb); f(b[0] ? cp : "l"); const char *cq = "cq"; f(b[0] ? cq : cp); } f((b[0]++, b)); k(s.a); k(p->a); m(b); m("lit2");
  V<const char *> v; v.push(b); v.push(gb); v.push(s.nm); v.push("lit"); for (int i = 0; i < v.n; i++) printf("%s ", v.d[i]); printf("\n");
  V<char *> w; w.push(b); w.push(s.nm); w.d[0][0] = 'Q'; printf("%s %s %d\n", w.d[0], b, w.d[1] == s.nm);
  char (&ar)[4] = b; f(ar); V<int *> u; int a[3] = {7, 8, 9}; u.push(a); printf("%d\n", u.d[0][2]); H h(b); printf("%s\n", h.o);
  printf("%s\n", pick(b, gb)); const char *const &e = static_cast<const char *>(b); printf("%s\n", e); void *const &vp = b; printf("%d\n", vp == b); return 0; }
