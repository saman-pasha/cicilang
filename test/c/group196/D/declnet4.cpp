// declarators that C refuses: `restrict' and `_Atomic' of a type that takes them not, a result that is a function, rows of no size, a bracket's words, a bound's type (1.6.196) 
int f2(void)(void);
typedef int F(void); F g4(void);
int a9[2][];
typedef int A[]; A ax[2];
int f3(int a[][], int b[2][]);

// ... parameters of void, an empty enumeration, a typedef's initializer, a flexible array member, a record of its own type, an enumeration that is never completed (1.6.196) 
int f6(void, int);
int f7(void x);
int f8(int, void);
int f9(void *, ...);
int f10(...);
int f11(const void);
int f15(void, ...);
typedef void V; int f16(V);
int f17(V x, int);
typedef int T2 = 3;

int last2() { return zz; }
