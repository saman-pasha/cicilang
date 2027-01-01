#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
int main(void) { vector<int> v = [1, 2]; r := rbegin(v); push(v, 3); printf("%d\n", *r); return 0; }
