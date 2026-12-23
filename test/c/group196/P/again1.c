/* what C takes again at file scope, far from the first (1.6.196): a typedef of the same type, a tentative definition, a
   prototype after the definition, a tag of a member's the file's */
#define T(p) p##0, p##1, p##2, p##3, p##4, p##5, p##6, p##7, p##8, p##9
enum e { T(A0), T(A1), T(A2) };
struct s { int x; }; union u { int y; }; typedef int tt; typedef struct s ts;
int obj = 1; int obj2; int fn(int a) { return a + obj; }
enum e2 { T(B0), T(B1) }; struct in { struct nested { int z; } n; };
typedef int tt; typedef struct s ts; int obj2; int fn(int); int obj2 = 3; extern int obj;
int main(void) { return fn(1); }
