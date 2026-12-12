// GCC'S noreturn ON A POINTER TO A FUNCTION (1.6.129; GCC's manual, Common Function Attributes: the attribute applies to a pointer's
// function type): a call through such a pointer, and through a typedef's, ends its path, as a call of a function declared
// not to return does; the mark was dropped, and the memory live after the call was refused. Each call in a child of its own
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>
static void (*die)(int) __attribute__((noreturn)) = exit;
typedef void (*stop_t)(int) __attribute__((__noreturn__));
static stop_t halt = _exit;
static int length(const char *s, int bad) {
    char *p = (char *)malloc(4);
    if (!p) return -1;
    if (bad == 1) { die(11); } else if (bad == 2) { halt(12); } else { free(p); }
    return (int)sizeof s;
}
static int in_child(int bad) {
    fflush(stdout);
    pid_t k = fork();
    if (k == 0) { (void)length("ab", bad); _exit(0); }
    int st = 0;
    waitpid(k, &st, 0);
    return WIFEXITED(st) ? WEXITSTATUS(st) : -1;
}
int main(void) {
    printf("%d %d %d\n", length("ab", 0), in_child(1), in_child(2));
    return 0;
}
