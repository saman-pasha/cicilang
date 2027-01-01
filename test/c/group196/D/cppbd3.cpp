enum class E { a }; E e; double d; struct S { int a; };
int f() { int x[e]; int y[d]; int *p = 0; int z[p]; S s; int w[s]; return 0; }
struct T { int m[2.5]; int n[E::a]; };
int g(int a[e]);
int g2(int b[1.5f]);
int h[d];
int i[E::a];
typedef int tt[2.5];
