/* a library function in no table that writes memory through an argument: argz_create's block never freed */
#define _GNU_SOURCE
#include <argz.h>
#include <stdio.h>
#include <stdlib.h>
int main(void) { char *z; size_t n; if (argz_create_sep("a:b", ':', &z, &n) != 0) return 1; printf("%zu %s\n", n, z); return 0; }
