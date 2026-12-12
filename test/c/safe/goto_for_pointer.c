/* a goto into a for that declares a pointer: the jump passes the declaration, and the check would follow the garbage of a pointer that holds no value yet (1.6.126) */
#include <stdio.h>
int main(void) { const char *s = "ab"; int n = 0; goto in; for (const char *p = s; *p; p++) { in: n++; break; } printf("%d\n", n); return 0; }
