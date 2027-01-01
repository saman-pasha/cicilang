/* folds.c -- arrays whose bound folds and is no constant expression, clang's -Wgnu-folding-constant (1.6.183): a file's object,
   typedef and pointer, a record's member on a later line and an anonymous one's, a block's static and extern one and a block's
   record's member, by a const object, a floating value and a comma; a cast's own literal, an enumerator, sizeof and a builtin
   that folds are constants, and a block's own array and a parameter's say nothing */
const int n = 3;
static const int sn = 2;
const long ln = 4;
const double dn = 2.0;
int a1[(int)(1.5 * 2)];
int a2[((void)0, 2)];
int a3[(int)2.5];
int a4[sizeof(a1) + n];
int a5[n ? 2 : 3];
int a6[(int)dn];
int a7[sn + ln];
typedef int T1[n];
int (*p1)[n];
struct S2 { int m; int z[n]; } s2;
union U { int u[n]; };
int f(int x[n]);
int main(void) {
  static int d[n], e[2];
  extern int g[n];
  typedef int T2[n];
  return d[0] + e[0];
}

int a8[n][n];
int b8[2][n];
int (*c8)[n][2];
int d8[n], e8[n];
struct T8 {
  int x;
  int
    y[n];
  struct { int w[n]; } in;
};
void f8(void) { struct U { int v[n]; } u; (void)u; }
int a9[__builtin_popcount(7)];
int b9[__builtin_constant_p(1) + 1];
int c9[(int)1e1];
int d9[(int)(float)2.0];
int e9[(int)-2.5 + 4];
int f9[1 ? 2 : 3];
int g9[(1 ? 2 : 3)];
int h9[(int)(2.0 > 1.0) + 1];
int i9[(long)&((struct {int x; int y;} *)0)->y];
int j9[__builtin_offsetof(struct {int x; int y;}, y)];
int k9[(_Bool)2 + 1];
enum { EN = 2 };
int en[EN];
int sz[sizeof(a1) + sizeof(int)];
int last(void) { switch (0) { case 1: break; } return 0; }
static int
  fb[n],
  fc[n];
