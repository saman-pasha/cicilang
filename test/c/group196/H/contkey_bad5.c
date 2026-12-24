/* a function that takes the container may put another element last */
#include <stdio.h>
#include <vector.pl>
extern void turn(vector<int *> *pv);
int main(void) { int a = 1; vector<int *> v; push(v, &a); { int b = 2; push(v, &b); turn(&v); pop(v); } printf("%d\n", *v[0]); return 0; }
