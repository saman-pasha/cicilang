/* strtok_r's save pointer holds a place in the string: a local array's may not go into a global (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static char *g;
static void f(void) { char text[16] = "a,b,c"; char *save; strtok_r(text, ",", &save); g = save; }
int main(void) { f(); puts(g); return 0; }
