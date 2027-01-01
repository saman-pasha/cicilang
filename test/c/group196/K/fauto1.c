#include <stdio.h>
#include <string.h>
struct S { char c; int i; double d; short a[3]; void *p; _Bool b; }; union U { char c; long l; }; enum E { A }; struct F { float f; char c; long double l; };
static void show(const char *n, const void *p, unsigned long k) { const unsigned char *b = p; printf("%s:", n); for (unsigned long i = 0; i < k; i++) printf(" %02x", b[i]); printf("\n"); }
__attribute__((noinline)) void dirty(void) { volatile char b[600]; for (int i = 0; i < 600; i++) b[i] = i * 7 + 1; }
__attribute__((noinline)) void locals(int n) {
  int i; float f; double d; struct S s; union U u; int arr[7]; char buf[24]; _Complex double c; _Bool b; short h; long l; void *p; enum E e; int m[2][2]; struct S sa[2]; int k = 3; char t[4] = "a"; unsigned char bf[n];
  show("i", &i, sizeof i); show("f", &f, sizeof f); show("d", &d, sizeof d); show("s", &s, sizeof s); show("u", &u, sizeof u); show("arr", arr, sizeof arr); show("buf", buf, sizeof buf); show("c", &c, sizeof c); show("b", &b, 1);
  show("h", &h, sizeof h); show("l", &l, sizeof l); show("p", &p, sizeof p); show("e", &e, sizeof e); show("m", m, sizeof m); show("sa", sa, sizeof sa); show("k", &k, sizeof k); show("t", t, sizeof t); show("bf", bf, sizeof bf);
  for (int j = 0; j < 2; j++) { int q; show("q", &q, sizeof q); q = j; }
}
__attribute__((noinline)) int jump(int k) { goto in; { int z; in: if (k) z = 1; return z; } }
int main(void) { dirty(); locals(5); dirty(); locals(9); printf("%d\n", jump(1)); return 0; }
