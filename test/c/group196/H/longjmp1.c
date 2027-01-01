/* a setjmp's value kept in a local and tested, and what each path knows of the jumps: a write on another branch, before a
   break, a continue or a goto is not the jump's, and a second setjmp of the buffer ends the first */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, c); }
static int kept(int k) { char *volatile buf = NULL; volatile int r = setjmp(env); if (r != 0) { free(buf); return r; } buf = malloc(10); work(k); free(buf); return -1; }
static int plain(int k) { char *volatile buf = NULL; int r = setjmp(env); if (r) { free(buf); return r + 10; } buf = malloc(10); work(k); free(buf); return -1; }
static int assigned(int k) { char *volatile buf = NULL; int r; if ((r = setjmp(env)) != 0) { free(buf); return r + 20; } buf = malloc(10); work(k); free(buf); return -1; }
static int between(int k) { char *volatile buf = NULL; int n = 3; int r = setjmp(env); int m = n + 1; if (0 == k) m++; if (!r) { buf = malloc(10); work(k); free(buf); return -m; } free(buf); return r + 30; }
static int number(int k) { char *volatile buf = NULL; int r = setjmp(env); if (r == 2) { free(buf); return 40; } if (r != 0) { free(buf); return 41; } buf = malloc(10); work(k); free(buf); return -1; }
static int sw(int k) { char *volatile buf = NULL; int r = setjmp(env); switch (r) { case 0: break; case 1: free(buf); return 50; default: free(buf); return 51; } buf = malloc(10); work(k); free(buf); return -1; }
static int nozero(int k) { char *volatile buf = NULL; switch (setjmp(env)) { case 1: free(buf); return 60; case 2: free(buf); return 61; default: free(buf); buf = NULL; } buf = malloc(10); if (k < 3) work(k); free(buf); return -1; }
static int branch(int k) { char *p = malloc(4); if (!p) return 1; if (setjmp(env)) { free(p); return 70; } if (k > 5) { free(p); p = malloc(8); } else longjmp(env, 1); free(p); return -1; }
static int breaks(int k) { char *p = malloc(4); if (!p) return 1; if (setjmp(env)) { free(p); return 80; } do { if (k > 5) { free(p); p = malloc(8); break; } longjmp(env, 1); } while (0); free(p); return -1; }
static int continues(int k) {
    for (int i = 0; i < 1; i++) { char *p = malloc(4); if (!p) return 2; p[0] = 'a'; if (setjmp(env) == 0) { if (k > 5) { free(p); p = NULL; continue; } longjmp(env, 1); } k = p[0]; free(p); return k; }
    return -1;
}
static int gotos(int k) { char *p = malloc(4); if (!p) return 1; if (setjmp(env)) { free(p); return 90; } if (k > 5) { free(p); p = malloc(8); goto out; } longjmp(env, 1); out: free(p); return -1; }
static int again(int k) { char *p = NULL; if (setjmp(env)) return 1; p = malloc(4); if (!p) return 1; if (setjmp(env)) { free(p); return 100; } if (k) longjmp(env, 1); free(p); return -1; }
static int hides(int k) { jmp_buf env; if (setjmp(env) != 0) return 110; if (k) longjmp(env, 1); return -1; }
int main(void) {
    int (*const fs[])(int) = { kept, plain, assigned, between, number, sw, nozero, branch, breaks, continues, gotos, again };
    for (int i = 0; i < 12; i++) for (int k = 0; k < 10; k += 1 + (k == 2) * 5) printf("%d%s", fs[i](k), k == 9 ? "\n" : " ");
    char *p = malloc(4); if (!p) return 2;
    if (setjmp(env) != 0) { printf("main\n"); free(p); return 0; }
    printf("%d %d\n", hides(1), hides(0));
    longjmp(env, 1);
}
