#include <stdio.h>
#undef NULL
#include <stddef.h>
int main(void) { char *p = NULL; printf("%d\n", p == NULL); return 0; }
