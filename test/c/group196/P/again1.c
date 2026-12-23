/* a second definition at file scope, far from the first (1.6.196): each kind of name by its own table */
#define T(p) p##0, p##1, p##2, p##3, p##4, p##5, p##6, p##7, p##8, p##9
enum e { T(A0), T(A1), T(A2) };
struct s { int x; }; union u { int y; }; typedef int tt; typedef struct s ts;
int obj = 1; int obj2; int fn(int a) { return a + obj; }
enum e2 { T(B0), T(B1) }; struct in { struct nested { int z; } n; };
typedef int tt; typedef struct s ts; int obj2; int fn(int); int obj2 = 3; extern int obj;
#if K == 1
enum e3 { T(C0), A17 };
#elif K == 2
struct s { int x; };
#elif K == 3
struct u { int y; };
#elif K == 4
typedef long tt;
#elif K == 5
int obj = 2;
#elif K == 6
int fn(int a) { return a; }
#elif K == 7
long obj2;
#elif K == 8
long fn(int);
#elif K == 9
struct nested { int z; };
#elif K == 10
int k(void) { extern char obj; return obj; }
#endif
int main(void) { return fn(1); }
