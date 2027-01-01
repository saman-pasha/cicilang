#include <stdio.h>
#undef NULL
#include <stddef.h>
int main() { char *p = NULL; printf("%d\n", p == NULL); return 0; }
