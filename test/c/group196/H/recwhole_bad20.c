/* refused (1.6.141): a struct that owns, copied by value through a pointer parameter -- the caller's object frees the
   block that the copy freed */
#include <stdlib.h>
struct S { own int *q; };
static void take(struct S *a) { struct S t = *a; free(t.q); }
int main(void) {
    struct S a;
    a.q = malloc(4);
    take(&a);
    free(a.q);
    return 0;
}
