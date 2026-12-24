extern "C" int printf(const char *, ...);
struct Z { Z() { printf("Z "); } ~Z() { printf("~Z "); } };
struct Q { Q() { printf("Q "); } ~Q() { printf("~Q "); } };
struct M { int m = 1; };
struct A : M, Z { int a; };
struct B : Z, Q { int b; };
struct C : M, Z, Q { C() : Q() {} };
struct D : M, Z { D() : Z() { printf("D "); } };
int main() { { A a; } printf("\n"); { B b; } printf("\n"); { C c; } printf("\n"); { D d; } printf("\n"); }
