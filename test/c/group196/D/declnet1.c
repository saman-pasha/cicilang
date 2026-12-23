/* declarators that C refuses: `restrict' and `_Atomic' of a type that takes them not, a result that is a function, rows of no size, a bracket's words, a bound's type (1.6.196) */
restrict int x;
int restrict x2;
restrict int *x3;
int *restrict x4;
typedef int *ip; restrict ip x5;
_Atomic void av;
_Atomic int af(void);
_Atomic(int[3]) aa;
_Atomic(const int) ac;
int f2(void)(void);
typedef int F(void); F g4(void);
int a4[2.5];
int a9[2][];
typedef int A[]; A ax[2];
int f3(int a[][], int b[2][]);
int f4(int a[static 3], int b[const]);
int a10[static 3];
int a11[const 3];
void g3(void) { int a[2.5]; int *p = 0; int b[p]; (void)a; (void)b; }
int last(void) { return zz; }
