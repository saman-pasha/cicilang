#include <stdio.h>
int main(void) { int a[3] = {1, 2, 3}; double d[2] = {1.5, 2.5}; int i = 1; printf("%zu %zu %d %d\n", sizeof(1[d]), sizeof(i["ab"]), _Generic(1[d], double: 1, default: 2), _Generic(0["a"], char: 1, default: 2)); __auto_type x = 1[d]; printf("%f %d\n", x, i[a]); return 0; }
