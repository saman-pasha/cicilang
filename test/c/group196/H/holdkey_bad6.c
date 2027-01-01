/* a computed index may have stored over the element that a constant one names */
#include <stdio.h>
int main(int argc, char **argv) { (void)argv; int a = 1; int *v[2] = { 0, 0 }; v[0] = &a; { int b = 2; v[argc - 1] = &b; } printf("%d\n", *v[0]); return 0; }
