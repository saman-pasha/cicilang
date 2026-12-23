/* ... two of them, a thread's object's, each declarator's (1.6.196) */
static extern int x;
extern static int y;
typedef static int z;
register int g(void);
auto int h(void);
register int *rp, *g9(void);
typedef inline int t1;
typedef _Noreturn void t2(void);
typedef register int t3;
static register int sr;
static inline int si;
static _Thread_local int ok1;
typedef _Thread_local int t4;
register _Thread_local int t5;
_Thread_local int fthr(void);
static _Thread_local int fthr2(void);
inline struct S1 { int a; };
static struct S2 { int a; };
void m(void) { static int g2(void); auto int g3(void); register int g4(void); inline int g5(void); }
int m3(void) { return zz; }
register int two1, *two2 = 0, two3[3];
