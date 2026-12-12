/* strtok_r with a null string keeps the place that its save pointer holds (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static char *g;
static void f(void) { char text[16] = "a,b,c"; char *save; strtok_r(text, ",", &save); strtok_r(NULL, ",", &save); g = save; }
int main(void) { f(); puts(g); return 0; }
