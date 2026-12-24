/* functions no path of whose body returns: each call ends its caller's path, in a child of its own */
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>
static void togoto(int c) { if (c > 1) goto fail; puts("one"); fflush(stdout); exit(3); fail: puts("fail"); fflush(stdout); exit(4); }
static void byhand(int n) { again: if (n-- == 0) exit(5); printf("n %d\n", n); fflush(stdout); goto again; }
static void inner(int c) { switch (c) { case 0: { puts("zero"); case 1: puts("one"); fflush(stdout); exit(6); } default: exit(7); } }
static void run(int n) { if (n == 0) exit(8); run(n - 1); }
static void odd(int n);
static void even(int n) { if (n == 0) exit(9); odd(n - 1); }
static void odd(int n) { if (n == 0) exit(10); even(n - 1); }
static int usage(int c) { exit(c + 10); return 0; }
static void duff(int c) { switch (c % 3) { case 0: do { c--; case 1: c--; case 2: c--; } while (c > 0); } exit(12); }
static void intoloop(int c) { goto in; while (c > 0) { c -= 2; in: c--; if (c < -5) break; } exit(13); }
static void outof(int c) { for (;;) { if (c++ > 3) goto done; } done: exit(14); }
static void (*const die)(int) = exit;
static void (*stop)(int) = exit;
static void byptr(int c) { if (c) die(15); (*stop)(16); }
static int child(int which) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 'a';
    if (which == 0) { free(p); togoto(1); }
    if (which == 1) { free(p); togoto(2); }
    if (which == 2) { free(p); byhand(2); }
    if (which == 3) { free(p); inner(1); }
    if (which == 4) { free(p); run(3); }
    if (which == 5) { free(p); even(3); }
    if (which == 6) { free(p); usage(1); }
    if (which == 7) { free(p); duff(7); }
    if (which == 8) { free(p); intoloop(3); }
    if (which == 9) { free(p); outof(0); }
    if (which == 10) { free(p); die(17); }
    if (which == 11) { void (*const quit)(int) = exit; free(p); quit(18); }
    if (which == 12) { void (*bye)(int) = &exit; free(p); (*bye)(19); }
    if (which == 13) { free(p); byptr(0); }
    printf("%c %d\n", p[0], which); free(p);
    return 0;
}
int main(void) {
    for (int i = 0; i < 15; i++) {
        fflush(stdout);
        pid_t k = fork();
        if (k == 0) { int r = child(i); fflush(stdout); _exit(r); }
        int st = 0;
        waitpid(k, &st, 0);
        printf("%d: %d\n", i, WEXITSTATUS(st));
    }
    return 0;
}
