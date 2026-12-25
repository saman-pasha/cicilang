#include <stdio.h>
#pragma options align=packed
struct a { char a; int b; };
#pragma options align=reset
struct b { char a; int b; };
#pragma align=packed
struct c { char a; double b; };
#pragma align=natural
struct d { char a; double b; };
#pragma align=reset
#pragma align=power
struct e { char a; double b; };
#pragma options align=reset
#pragma options align=reset
#pragma align=reset
int main(void) { printf("%zu %zu %zu %zu %zu\n", sizeof(struct a), sizeof(struct b), sizeof(struct c), sizeof(struct d), sizeof(struct e)); return 0; }
