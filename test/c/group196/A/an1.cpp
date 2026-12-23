// objects of records of no name (1.6.204)
#include <cstdio>
template<class T> T id(T t) { return t; }
struct { int a, b; } g1 = { 1, 2 }, *gp = &g1; static struct { int q; } g2[2] = { { 3 }, { 4 } }; typedef struct { int a; } td; extern struct { int z; } ez[];
int main() {
  for (struct { int i; int j; } c = { 0, 1 }; c.i < 2; c.i++) printf("%d\n", c.j);
  if (struct { int v; operator bool() const { return v != 0; } } k = { 3 }; k) printf("%d\n", k.v);
  switch (struct { int v; } k = { 3 }; k.v) { case 3: printf("s\n"); }
  struct { int y; } n = { 6 }; const struct { int w; } m = { 7 }; struct { int f() { return 3; } } fo; union { int u; float f; } uu = { 5 };
  { struct { int a[2]; } arr[2] = { { { 1, 2 } }, { { 3, 4 } } }; printf("%d\n", arr[1].a[0]); }
  if (n.y) struct { int z; } zz = { 1 };
  union { int au; char ac; }; au = 3;
  auto l = [] { struct { int p; } r = { 8 }; return r.p; };
  printf("%d %d %d %d %d %d %d %d\n", g1.a, gp->b, g2[1].q, n.y, m.w, fo.f(), uu.u + au, l());
}
