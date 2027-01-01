// clang's builtins throw nothing: an owner stored through the function's out-parameter is live at va_end (1.6.218)
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
static int vprinted(char **out, const char *f, ...) { va_list ap; va_start(ap, f); int r = vasprintf(out, f, ap); va_end(ap); return r; }
int main(void) { char *v; int n = vprinted(&v, "%d%d", 1, 23); if (n < 0) return 1; printf("%s\n", v); free(v); return n; }
