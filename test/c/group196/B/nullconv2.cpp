// NULL is an integer of a pointer's width: the program is clang++'s (1.6.214)
#include <cstddef>
#include <cstdio>
int f(int x) { return x; }
int f2(int x) { return x + 1; }
int f2(char *p) { return p == 0; }
struct S { int a; double d; };
int g() { return NULL; }
double h() { return NULL; }
int main() {
  int a = f(NULL); double d = NULL; int b = 3 + NULL; int c = NULL + b; int e = NULL; long l = NULL;
  char ch = NULL; bool bo = NULL; int *p = NULL; float fl = NULL; e = NULL; e += NULL; unsigned u = NULL;
  int r1 = f2((char *)NULL);
  S s = { NULL, NULL }; int arr[2] = { NULL, 4 };
  if (a == NULL) b++; if (p == NULL) b++; if (NULL) b++; int t = b ? NULL : 4; int sh = 1 << NULL;
  printf("%d %g %d %d %d %ld %d %d %d %g %u %d %d %d %d %d %d %g\n", a, d, b, c, e, l, ch, bo, p == NULL, fl, u, r1, s.a, arr[0], t, sh, g(), h());
  switch (a) { case 0: puts("zero"); }
  long z = 3 * NULL; size_t n = sizeof(NULL); printf("%ld %zu\n", z, n);
}
