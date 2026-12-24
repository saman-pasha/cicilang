/* strtok's places read after the string's end */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int split(char *s, char **out, int max) { int n = 0; for (char *t = strtok(s, " "); t && n < max; t = strtok(NULL, " ")) out[n++] = t; return n; }
int main(void) { char *v[4]; int n; { char b[16] = "a bc d"; n = split(b, v, 4); } printf("%d %s\n", n, v[0]); return 0; }
