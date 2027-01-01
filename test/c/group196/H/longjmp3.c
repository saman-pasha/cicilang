/* an own field of a volatile record, and a volatile member, across a longjmp */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
struct st { own char *b; };
struct sv { own char *volatile b; int n; };
struct so { struct sv in; };
static void work(int c) { if (c) longjmp(env, 1); }
static int one(int k) { volatile struct st s = {0}; if (setjmp(env)) { free(s.b); return 1; } s.b = malloc(10); work(k); free(s.b); return 2; }
static int two(int k) { struct sv s = {0, 1}; if (setjmp(env)) { free(s.b); return 3; } s.b = malloc(10); work(k); free(s.b); return 4; }
static int three(int k) { struct so s = {{0, 1}}; if (setjmp(env)) { free(s.in.b); return 5; } s.in.b = malloc(10); work(k); free(s.in.b); return 6; }
int main(void) { printf("%d %d %d %d %d %d\n", one(0), one(1), two(0), two(1), three(0), three(1)); return 0; }
