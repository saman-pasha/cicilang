/* an own field that is not volatile, changed since the setjmp */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
struct st { own char *b; int n; };
static void work(int c) { if (c) longjmp(env, 1); }
int main(void) { struct st s = {0, 1}; if (setjmp(env)) { free(s.b); return 1; } s.b = malloc(10); work(1); free(s.b); return 0; }
