/* ... by computed indexes */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { const char **v = calloc(2, sizeof *v); if (!v) return 1; { char w[4] = "abc"; v[0] = w; v[1] = "a"; for (int i = 0, j = 1; i < j; i++, j--) { const char *t = v[i]; v[i] = v[j]; v[j] = t; } } printf("%s %s\n", v[0], v[1]); free(v); return 0; }
