struct S { static int a; static int b; int f(); };
int S::a __attribute__((section("foo"))) = 1;
__attribute__((unused)) int S::b = 2;
namespace n { extern int x; } int n::x __attribute__((aligned(16))) = 3;
#include <cstdio>
int main() { printf("%d %d\n", S::a + S::b, (int)((unsigned long)&n::x % 16)); }
