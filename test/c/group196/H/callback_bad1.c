/* the comparison's jump leaves a frame that holds new memory */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static int cmp(const void *a, const void *b) { if (*(const int *)a < 0) longjmp(env, 1); return *(const int *)a - *(const int *)b; }
static void f(void) { int *a = calloc(4, sizeof *a); if (!a) return; a[2] = -1; qsort(a, 4, sizeof a[0], cmp); free(a); }
int main(void) { if (setjmp(env)) return 0; f(); return 1; }
