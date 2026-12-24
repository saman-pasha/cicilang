#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
typedef struct bag { vector<int> v; int n; } bag;
static bag mb(void) { bag b = { [1, 2, 3], 7 }; return b; }
int main(void) { int *p = &mb().n; printf("%d\n", *p); return 0; }
