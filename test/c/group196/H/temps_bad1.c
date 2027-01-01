/* a pointer into a temporary read after its statement */
#include <stdio.h>
#include <string.pl>
static string str(const char *s) { string t = s; return t; }
int main(void) { const char *p = c_str(str("a long text that is on the heap")); puts(p); return 0; }
