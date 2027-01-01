// a path to an enumerator beside a local of its name
#include <cstdio>
enum class E { t = 5, u = 6 }; namespace n { enum class F { p = 8 }; } struct C { enum { k = 7 }; };
int main() { int u = 3, p = 4, k = 5; printf("%d %d %d\n", (int) E::u, (int) n::F::p, (int) C::k); E e = E::u; int a[(int) E::u]; printf("%d %d %d\n", (int) e, (int) sizeof a, u + p + k); switch (e) { case E::u: printf("u\n"); default: ; } auto g = E::u; printf("%d\n", (int) g); }
