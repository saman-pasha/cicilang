/* a record that holds an owner's borrow may not leave its function (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static struct tok bad(void) { own char *m = strdup("ab"); struct tok t = { m, 2 }; return t; }
int main(void) { struct tok t = bad(); printf("%d\n", t.n); return 0; }
