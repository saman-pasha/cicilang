/* ... and one returned with no tie */
#include <stdio.h>
#include <any.pl>
static any<> f(int *p) { any<> a = p; return a; }
int main(void) { int n = 1; any<> a = f(&n); printf("%d\n", *any_cast<int *>(a)); return 0; }
