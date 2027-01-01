int m11(int x[static 3]);
int m12(int n, int x[static 2][4], const char s[static 6]);
int m13(int n, int x[static n]);
int m14(int x[const static 3], int y[3]);
struct S { int a[2]; int *p; };
int f(int *q, struct S *s) {
  int a[2] = {0}, b[3] = {0}, c[4] = {0}, m[1][4]; char t[4] = "ab"; static int st[2]; extern int ext[];
  m11(a); m11(b); m11(c); m11(q); m11(0); m11((int *)0); m11(s->a); m11(st); m11(ext); m11(&a[0]); m11(a + 1);
  m12(1, m, "abc"); m12(1, m, "abcdef"); m12(1, 0, t);
  m13(1, a); m14(a, a);
  int (*fp)(int x[static 3]) = m11; fp(a);
  char *cc = (char *)a; (void)cc;
  return 0;
}
void v1(char buf[static 16]);
void v2(char buf[16]);
typedef int A3[3];
void v3(A3 x);
int g(char *p) { char b8[8]; unsigned char u[8]; int two[2]; v1(b8); v1(p); v2(b8); v3(two); v1((char *)u); v1((char *)two); v1(0); v2(0); return two[0]; }
