/* a library header's #pragma pack by name, in force after its #include (1.6.214) */
#include <pk4.h>
_Static_assert(sizeof(struct sys_s) == 6, "");
struct A { char c; double x; };
_Static_assert(sizeof(struct A) == 12, "");
#pragma pack(pop)
struct B { char c; double x; };
_Static_assert(sizeof(struct B) == 16, "");
