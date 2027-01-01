/* the last element, not popped, read */
#include <stdio.h>
#include <vector.pl>
int main(void) { int a = 1; vector<int *> v; push(v, &a); { int b = 2; push(v, &b); } printf("%d\n", *v[len(v) - 1]); return 0; }
