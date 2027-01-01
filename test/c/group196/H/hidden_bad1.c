#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void stop(void) { exit(3); } static void go(void (*stop)(void)) { stop(); } static void no(void) { puts("no"); }
int main(void) { own char *a = strdup("x"); go(no); return 0; }
