// A SWITCH THAT NO PATH LEAVES, AND A CONDITIONAL WITH AN ARM THAT DOES NOT RETURN (1.6.128): a function whose body ends in a
// switch with a default label, no break out of it and a last label whose statements end the program returns never, so
// a call of it ends its path; and a conditional one of whose arms does not return goes on with the other arm's state.
// Each case that ends the program runs in a child of its own
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static void die(int c) {
    switch (c) {
    case 1: fflush(stdout); exit(11);
    case 2:
    case 3: exit(12);
    default: exit(13);
    }
}
static void stop(int c) {                 // a switch of a default alone, whose statement is a call that returns never
    switch (c) { default: die(c); }
}
static void spin(int c) {                 // the last label's statements end in a loop that nothing leaves
    switch (c) {
    case 0: exit(14);
    default:
        for (;;) { if (c > 0) exit(15); c++; }
    }
}
static int in_child(void (*f)(int), int c) {
    fflush(stdout);
    pid_t k = fork();
    if (k == 0) { f(c); _exit(0); }
    int st = 0;
    waitpid(k, &st, 0);
    return WIFEXITED(st) ? WEXITSTATUS(st) : -1;
}

static int length(const char *s, int bad) {     // the path of die() ends: p is freed on the other
    char *p = strdup(s);
    if (!p) return -1;
    if (bad) { die(1); } else { free(p); }
    return (int)strlen(s);
}
static int first(const char *s, int bad) {      // ... and of stop() and spin()
    char *p = strdup(s);
    if (!p) return -1;
    int c = p[0];
    if (bad == 1) { stop(2); }
    else if (bad == 2) { spin(0); }
    else { free(p); }
    return c;
}
static int arm(const char *s, int bad) {        // a conditional's arm that does not return
    char *p = strdup(s);
    if (!p) return -1;
    int c = p[1];
    bad ? exit(16) : free(p);
    return c;
}
static int arm2(const char *s, int bad) {       // ... the first arm goes on, the second ends
    char *p = strdup(s);
    if (!p) return -1;
    int c = p[2];
    !bad ? free(p) : die(9);
    return c;
}
static void arm_child(int bad) { (void)arm("abc", bad); }
static void arm2_child(int bad) { (void)arm2("abc", bad); }

int main(void) {
    printf("%d %d %d %d\n", length("abcd", 0), first("xyz", 0), arm("abc", 0), arm2("abc", 0));
    printf("%d %d %d %d\n", in_child(die, 1), in_child(die, 2), in_child(die, 3), in_child(die, 7));
    printf("%d %d %d\n", in_child(stop, 5), in_child(spin, 0), in_child(spin, 1));
    printf("%d %d\n", in_child(arm_child, 1), in_child(arm2_child, 1));
    return 0;
}
