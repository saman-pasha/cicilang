#include <stdio.h>
#include <stdlib.h>
#include <map.pl>
int main(void) { map<int, int> m = [1: 2]; r := rbegin(m); printf("%d\n", *r); return 0; }
