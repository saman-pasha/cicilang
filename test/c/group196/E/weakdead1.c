/* an alias pragma of a target that nothing declares makes no alias, and clang's word of an identifier that is never declared (1.6.196) */
#include <stdio.h>
int h2(void) { return 9; } int g(void) { return 7; } int v = 3;
#pragma weak h2 = g2
int h2(void);
#pragma weak never1
#pragma weak al = nosuch
#pragma weak later
#pragma weak h3 = g
int h3(void);
#pragma weak vv = v
extern int vv;
int later(void) { return h2(); }
int main(void) { printf("%d %d %d %d\n", h2(), h3(), vv, later()); return 0; }
