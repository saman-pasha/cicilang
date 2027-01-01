__attribute__((const)) int y;
__attribute__((pure)) int *py;
__attribute__((const)) void (*fp)(void);
__attribute__((pure)) int (*fq)(int);
int (*fr)(void) __attribute__((const));
struct S { __attribute__((const)) int m; __attribute__((pure)) void (*pm)(void); };
typedef __attribute__((const)) int (*FT)(void);
__attribute__((const)) int ya[2];
int f(__attribute__((const)) int a) { __attribute__((pure)) int b = a; return b; }
typedef __attribute__((const)) int F(void);
typedef __attribute__((const)) int I;
typedef __attribute__((pure)) int *IP;
__attribute__((const)) int (*fa[2])(void);
__attribute__((pure, const)) int y4;
__attribute__((const, pure)) int *z4;
void __attribute__((const)) (*fq3)(void);
int (* __attribute__((pure)) fr2)(int);
int __attribute__((const)) *(*fs3)(void);
void g(void) { __attribute__((const)) int *lp = 0; __attribute__((pure)) void (*lf)(void) = 0; (void)lp; (void)lf; }
__attribute__((const, const)) int y5;
__attribute__((const)) int __attribute__((const)) *z5;
__attribute__((pure)) int **pp5;
int * __attribute__((pure)) * pq5;
__attribute__((const)) int (*(*fx5)(void))(int);
__attribute__((const)) int *(*fa5[2])(void);
__attribute__((const)) __attribute__((const)) int y6;
int __attribute__((pure)) (*fr5)(void) __attribute__((pure));
#define PURE __attribute__((pure))
PURE int m1;
#define DECL(n) __attribute__((const)) int n;
DECL(m2)
#define NAME m3
__attribute__((const)) int NAME;
__attribute__((const)) int m4 = 1, m5;
#define fpm(x) x
__attribute__((const)) int (*fpm)(void);
#define OBJ ob1
__attribute__((const)) int (*OBJ)(void);
#define fpo(x) x
__attribute__((const)) int fpo;
int main(void) { g(); return f(1) + y; }
