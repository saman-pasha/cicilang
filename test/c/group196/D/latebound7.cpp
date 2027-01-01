#include <cstdio>
constexpr int f(int a) { return a + 1; }
struct A { enum { e = f(2), e2 }; int a[e2]; };
struct B { typedef int Ar[f(2)]; Ar x; using Br = char[f(4)]; Br y[f(1)]; };
struct alignas(f(7)) C { char c; };
struct D { alignas(f(15)) char c; char d; };
struct E { static_assert(f(1) == 2, ""); static constexpr bool b = f(1) == 2; char c[b ? 7 : 9]; };
int main() { printf("%d %d %d %d %d %d\n", (int) sizeof(A), (int) sizeof(B), (int) alignof(C), (int) sizeof(D), (int) sizeof(E), A::e2); }
