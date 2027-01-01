#define API static
static _Noreturn inline int k1;
int restrict *p2;
_Thread_local typedef int T3;
struct M4 { _Thread_local int a; };
API extern int x5;
int f6(static int a[static 3]);
int f7(int a[static 3], int b[restrict]);
int f8(a, b) register int a; int b; { return a + b; }
struct P9 { int x; } static s9 = { 1 }, *const q9 = &s9;
extern inline int f10(int *restrict p, register int k); extern __typeof__(f10) g10; static int (*h10)(static int);
register int f11(void);
auto int x12;
int main(void) { return 0; }
