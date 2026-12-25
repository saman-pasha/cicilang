typedef int I; typedef struct S *lt1; struct S { int v; };
namespace q { using I = ::I; using lt1 = ::lt1; I f(I a, lt1 b) { return a + b->v; } }
int main() { S s{3}; q::I k = 2; return q::f(k, &s) - 5; }
