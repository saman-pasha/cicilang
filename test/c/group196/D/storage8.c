/* a name bound to a register by GNU's asm stands at file scope, `register' and all (1.6.196) */
#include <stdio.h>
register unsigned long sp __asm__("rsp");
int main(void) { unsigned long a = sp; printf("%d\n", a != 0); return 0; }
