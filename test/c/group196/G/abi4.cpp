extern "C" int printf(const char *, ...);
struct A { _Alignas(16) int a; }; struct B { alignas(16) int a; }; _Alignas(32) int g; struct alignas(16) C { int a; }; struct D { char c; _Alignas(double) char d; };
int main() { _Alignas(64) int l; printf("%d %d %d %d %d %d %d %d\n", (int)sizeof(A), (int)sizeof(B), (int)alignof(A), (int)((unsigned long)&g % 32), (int)((unsigned long)&l % 64), (int)sizeof(C), (int)sizeof(D), (int)_Alignof(A)); }
