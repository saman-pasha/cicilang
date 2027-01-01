extern "C" int printf(const char *, ...);
struct E { E(int k = 1) { printf("E%d ", k); } ~E() { printf("~E "); } }; struct Em { };
struct M { int m = 1; };
struct A2 : M, E { int z; }; struct A4 : M, Em { int z; }; struct A5 : M { int z; };
void f(A2 a) { printf("%d %d ", a.m, a.z); }
void f4(A4 a) { printf("%d %d ", a.m, a.z); } void f5(A5 a) { printf("%d %d ", a.m, a.z); }
int main() { f(A2{{5}, {}, 6}); A2 x = A2{{5}, {}, 6}; f4(A4{{3}, {}, 4}); }
