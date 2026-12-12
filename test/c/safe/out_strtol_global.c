/* strtol's end pointer holds a place in the string: a local array's may not go into a global (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static const char *g;
static void f(void) { char buf[8] = "12x"; char *end; strtol(buf, &end, 10); g = end; }
int main(void) { f(); puts(g); return 0; }
