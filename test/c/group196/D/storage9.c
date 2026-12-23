/* the faults of a global register variable's declaration, and its address (1.6.196) */
#include <stdio.h>
register unsigned long sp __asm__("rsp");
extern register unsigned long sp2 __asm__("rsp");
register void *fp __asm__("rsp");
register unsigned long r12 __asm__("r12");
register unsigned int esz __asm__("rsp");
register unsigned long bogus __asm__("nosuch");
register unsigned long noasm;
register struct S { int a; } rs __asm__("rsp");
register unsigned long ini __asm__("rsp") = 5;
int main(void) { unsigned long a = sp; char *p = fp; unsigned long *q = &sp; sp += 0; sp++; sp--; return (char *)a == p; }
