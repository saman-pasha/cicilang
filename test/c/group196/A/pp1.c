#include <stdio.h>
#pragma pack(push, 1)
#define P _Pragma("pack(pop)")
struct a { char c; int i; };
P
struct b { char c; int i; };
#define PACKED(n) _Pragma("pack(push, 2)") struct n { char c; int i; }; _Pragma("pack(pop)")
PACKED(d)
struct e { char c; int i; };
int main(void) { printf("%zu %zu %zu %zu\n", sizeof(struct a), sizeof(struct b), sizeof(struct d), sizeof(struct e)); return 0; }
