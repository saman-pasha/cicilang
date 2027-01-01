/* a pointer to the container stores in it past its last element: the one key holds all */
#include <stdio.h>
#include <vector.pl>
int main(void) { int a = 1; vector<int *> v, w; push(v, &a); vector<int *> *pv = &w; pv = &v; { int b = 2; push(v, &a); (*pv)[1] = &b; push(v, &a); pop(v); } printf("%d\n", *v[1]); return 0; }
