/* STRTOK_R ANSWERS A PLACE IN ITS FIRST ARGUMENT (1.6.83): a local array's, which the return outlives */
#include <string.h>
static char *f(void) { char s[] = "a,b"; char *save; return strtok_r(s, ",", &save); }
int main(void) { return f() != 0; }
