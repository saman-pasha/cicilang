/* refused (1.6.141): a struct that owns, handed by value through a pointer that borrows it -- the callee's copy owns
   the block beside the struct */
#include <stdlib.h>
struct S { own int *q; };
static void eat(struct S s) { free(s.q); }
int main(void) {
    struct S a;
    a.q = malloc(4);
    struct S *p = &a;
    eat(*p);
    free(a.q);
    return 0;
}
