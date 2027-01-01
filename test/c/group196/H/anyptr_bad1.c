/* an any that holds the address of a block's local, used after the block */
#include <stdio.h>
#include <any.pl>
int main(void) { any<> a = 1; { int n = 2; int *p = &n; any<> b = p; a = b; } printf("%d\n", *any_cast<int *>(a)); return 0; }
