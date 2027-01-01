// ... C23's (1.6.219)
#include <stdio.h>
enum : char { Fa = 'a' }; enum : unsigned long { Fd = 1 }; int main(void) { enum : short { L1 = 5 }; printf("%zu %zu %zu %d %d\n", sizeof(Fa), sizeof(Fd), sizeof(L1), Fa + 1, _Generic(Fa, char: 1, int: 2, default: 3)); int a[Fa]; printf("%zu\n", sizeof a / sizeof *a); return 0; }
