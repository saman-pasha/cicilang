/* the copied record's member that held it */
#include <stdio.h>
struct P { int *a, *b; };
int main(void) { int x = 1; struct P q; { int y = 2; struct P p = { &x, &y }; q = p; } printf("%d\n", *q.b); return 0; }
