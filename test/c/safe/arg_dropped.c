/* new memory handed to a plain parameter of the program's own function is thrown away (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void use(const char *s) { puts(s); }
int main(void) { use(strdup("x")); return 0; }
