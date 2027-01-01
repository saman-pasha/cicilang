#include <stdlib.h>
static int a = 3;
struct S { int *p; } g = { &a };
void rel(struct S *sp) { int *q = sp->p; free(q); }
int main(void) { rel(&g); return 0; }
