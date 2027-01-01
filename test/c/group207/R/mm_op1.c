#include <stdlib.h>
#include <stdio.h>
int leak1(int n) { { int t[3] = {1, 2, 3}; n += t[1]; } { int *t = malloc(8); t[0] = 4; int *q = t; n += q[0]; } return n; }
