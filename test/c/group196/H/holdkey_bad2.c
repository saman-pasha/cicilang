/* ... by an index of no constant */
#include <stdio.h>
int main(int argc, char **argv) { (void)argv; int a = 1; int *v[2] = { &a, 0 }; { int b = 2; v[1] = &b; } printf("%d\n", *v[argc % 2]); return 0; }
