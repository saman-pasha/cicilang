#include <stdio.h>
int x, arr[2]; int f(void) { return 0; }
_Bool a = "x", b = arr, c = &x, d = f, e = (void *)0;
int main(void) { static _Bool s = &x; printf("%d%d%d%d%d%d\n", a, b, c, d, e, s); return 0; }
