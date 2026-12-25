#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void no(int n) { printf("%d", n); } static void go(void (*exit)(int)) { exit(1); }
int main(void) { own char *a = strdup("x"); go(no); return 0; }
