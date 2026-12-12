/* an out-parameter's pointer that holds a place in a local array may not leave (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void split(char *s, char **left, char **right) { char *p = strchr(s, '='); if (p) { *p = 0; *right = p + 1; } else *right = s; *left = s; }
static char *bad(void) { char text[8] = "a=b"; char *l, *r; split(text, &l, &r); return r; }
int main(void) { puts(bad()); return 0; }
