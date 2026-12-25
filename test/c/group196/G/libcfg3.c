#include <stdio.h>
#define TMPL_T int
#define TMPL_NAME add_int
#include <tmpl.h>
#undef TMPL_T
#undef TMPL_NAME
#define TMPL_T double
#define TMPL_NAME add_dbl
#include <tmpl.h>
int main(void) { printf("%d %g\n", add_int(3, 4), add_dbl(1.5, 2)); return 0; }
