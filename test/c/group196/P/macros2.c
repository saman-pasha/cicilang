/* a macro's body among skipped groups (1.6.196): a specifier written twice by the #define in force where the name stands, those of the
   groups that the run skips aside */
#include <stdio.h>
#ifdef NOPE
#define Q const
#endif
#define Q const const
#if 0
#undef Q
#define Q const
#endif
Q int x1 = 1;
#undef Q
#ifdef NOPE
#define Q const const
#else
#define Q const
#endif
Q int x2 = 2;
#if 1
#undef Q
#if 0
#define Q const
#elif 1
#define Q volatile const volatile
#endif
#endif
Q int x3 = 3;
#undef Q
#define Q static
Q int x4 = 4;
int main(void) { printf("%d %d %d %d\n", x1, x2, x3, x4); return 0; }
