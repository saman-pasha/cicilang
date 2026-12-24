extern "C" int printf(const char *, ...);
struct Z { int z; Z() : z(3) { printf("Z "); } ~Z() { printf("~Z "); } };
struct M { int m = 1; };
struct P { int p; };
struct A : P, Z { int a; };
struct B : P, M { int b; };
int main() { { A a; printf("%d", a.z); } printf("\n"); { B b; printf("%d", b.m); } printf("\n"); }
