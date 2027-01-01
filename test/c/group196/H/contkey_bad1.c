/* an element before the last, which held the ended local's address, read */
#include <stdio.h>
#include <vector.pl>
int main(void) { int a = 1; vector<int *> v; { int b = 2; push(v, &b); push(v, &a); } printf("%d\n", *v[0]); return 0; }
