/* the storage words of an object, a function, a member, a block's declaration and a for's (1.6.196; C17 6.7.1, 6.7.4, 6.8.5/3) */
register int r;
auto int s;
inline int t;
_Noreturn int u;
extern typedef int v;
struct S { static int a; extern int b; register int c; typedef int d; inline int e; };
int f(void) { static extern int x; extern static int y; _Noreturn int k; inline int j; typedef static int m; return zz; }
register int g(void);
auto int h(void) { return 0; }
static typedef struct Q { int a; } Q;
void m(void) { static int g2(void); auto int g3(void); register int g4(void); inline int g5(void); for (static int i = 0; i < 3; i++) ; for (extern int j; ; ) ; }
