/* a pointer declared with no initializer whose free in a loop's later pass has the value of the one before */
#include <stdio.h>
#include <stdlib.h>
static int a(void) { char *p; int n = 0; for (int i = 0; i < 3; i++) { if (i) { free(p); n++; } p = NULL; } return n; }
static int b(void) { char *p; int n = 0; while (n < 3) { if (n > 0) free(p); p = NULL; n++; } return n; }
static int c(void) { char *p; int n = 0; again: if (n > 0) free(p); p = NULL; if (++n < 3) goto again; return n; }
int main(void) { printf("%d %d %d\n", a(), b(), c()); return 0; }
