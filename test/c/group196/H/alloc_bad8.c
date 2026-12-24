/* an in-out parameter's memory never freed */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int ensure(char **out) { if (*out == NULL) { *out = malloc(4); if (*out == NULL) return -1; (*out)[0] = 65; } return 0; }
int main(void) { char *p = NULL; if (ensure(&p) != 0) return 1; printf("%%c\n", p[0]); return 0; }
