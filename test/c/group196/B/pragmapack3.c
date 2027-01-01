/* #pragma pack in a header: the header's pushes, its pop by name and its lines that are ignored (1.6.214) */
#include "pragmapack3.h"
#define CAP(n) n
_Static_assert(sizeof(struct H1) == 6 && sizeof(struct H2) == 5 && sizeof(struct H3) == 8, "");
#pragma pack(CAP(1))
struct A { char c; int x; };
_Static_assert(sizeof(struct A) == 5, "");
#pragma pack()
#pragma pack(push, 1)
#pragma pack(push, a)
#pragma pack(4)
#pragma pack(pop, a)
struct B { char c; int x; };
_Static_assert(sizeof(struct B) == 5, "");
#pragma pack(pop)
struct C { char c; int x; };
_Static_assert(sizeof(struct C) == 8, "");
int main(void) { return 0; }
