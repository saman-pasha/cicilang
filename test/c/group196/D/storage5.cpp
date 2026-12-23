// the storage words that C++ refuses in an object's, a function's, a member's and a block's declaration (1.6.196)
static extern int x;
extern static int y;
typedef static int z;
_Noreturn int u;
extern typedef int v;
struct S { extern int b; inline int e; static inline int ok = 1; mutable int m; };
int f(void) { static extern int x; _Noreturn int k; inline int j; typedef static int m; return zz; }
typedef inline int t1;
static _Thread_local int ok1;
typedef _Thread_local int t4;
_Thread_local int fthr(void);
inline struct S1 { int a; };
void m(void) { static int g2(void); inline int g5(void); static S s(S()); }
