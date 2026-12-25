// ... more of them: C++17's concept, C's storage class at file scope, a type with no scope after typename, and two declarations of one name
typedef int T1; struct I;
concept Q = true;
extern int ee; static int ee;
int e4; static int e4;
void g1(); static void g1();
void g2(int); static void g2(char);
auto int v1;
struct Q1 { struct I i; };
explicit int xx;
typename T1 tt;
void g4(int a = 1); void g4(int a = 2);
void g5(int a, int b = 1); void g5(int a = 2, int b);
namespace n { void g4(int a = 1); extern int ee; void g9(int a, int b = 3); void g9(int a, int b = 3); }
struct S { friend void g10(int); void m(int a = 1); }; void g10(int = 1); void S::m(int a = 1) { }
