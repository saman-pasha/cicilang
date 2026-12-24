/* noreturn_ptr.c (1.6.15): a call through a pointer that the program gives more than one function goes on: the pointer's
   type is its declaration's, and `void (*f)(int)' names no such mark, as clang has it -- new memory still live after the
   call is refused at main's return. A pointer that holds one function for good is that function (1.6.196) */
#include <stdlib.h>
static void other(int c) { (void)c; }
int main(int argc, char **argv) {
    void (*f)(int) = exit;
    if (argc > 7) f = other;
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    f(3);
    (void)argv;
    return 0;
}
