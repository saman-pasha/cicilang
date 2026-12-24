#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
int main(void) { vector<int> v = [1, 2]; r := rbegin(v); int *p = &*r; push(v, 3); printf("%d\n", *p); return 0; }
