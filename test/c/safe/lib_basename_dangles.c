/* BASENAME ANSWERS A PLACE IN ITS ARGUMENT (1.6.83): a local array's, which the return outlives */
#include <libgen.h>
static char *f(void) { char p[] = "/a/b"; return basename(p); }
int main(void) { return f() != 0; }
