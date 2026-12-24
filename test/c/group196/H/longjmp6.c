/* a signal's handler that jumps by siglongjmp, by signal and by sigaction; what it finds is volatile or not touched since */
#define _POSIX_C_SOURCE 200809L
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static sigjmp_buf env, env2;
static void on(int s) { siglongjmp(env, s); }
static void on2(int s) { (void)s; siglongjmp(env2, 1); }
static void quiet(int s) { (void)s; }
static int one(void) {
    char *volatile buf = NULL;
    signal(SIGUSR1, on);
    if (sigsetjmp(env, 1) != 0) { signal(SIGUSR1, SIG_DFL); free(buf); return 1; }
    buf = malloc(16);
    raise(SIGUSR1);
    signal(SIGUSR1, SIG_DFL); free(buf); buf = NULL;
    return 2;
}
static int two(void) {
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = on2;
    sigemptyset(&sa.sa_mask);
    if (sigsetjmp(env2, 1)) return 3;
    sigaction(SIGUSR2, &sa, NULL);
    raise(SIGUSR2);
    return 4;
}
int main(void) { signal(SIGHUP, quiet); printf("%d %d\n", one(), two()); return 0; }
