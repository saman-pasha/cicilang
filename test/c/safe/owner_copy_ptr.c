/* refused (1.6.141): a struct that owns, copied by value through a pointer that borrows it -- the copy's own field
   was taken as a new owner, and the struct freed its block a second time */
#include <stdlib.h>
struct S { own int *q; };
int main(void) {
    struct S a;
    a.q = malloc(4);
    struct S *p = &a;
    struct S x = *p;
    free(x.q);
    free(a.q);
    return 0;
}
