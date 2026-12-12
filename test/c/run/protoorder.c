/* protoorder.c -- calls of functions with no prototype, by the declarations that stand before the call (1.6.126; C17
   6.2.1/7, 6.2.7/3, 6.5.2.2/6). A call before a later definition with a prototype was held to that prototype, `too many
   arguments to function call', and one after `int g(); int g(int a) { ... }' to no prototype; a K&R definition's other
   count of arguments was refused, where clang warns and builds the call with the arguments that it has. */
#include <stdio.h>

int add();                                              /* no prototype yet */
static int early(void) { return add(2, 3); }            /* by the default argument promotions */
int add(int a, int b) { return a + b; }                 /* the prototype, from here on */

int twice();
int twice(x) int x; { return 2 * x; }                   /* a K&R definition: its count is known, its types not */

int none() { return 7; }
int pair(a, b) int a; int b; { return a * 10 + b; }

int (*through)();

int main(void) {
    through = none;
    printf("%d %d %d\n", early(), add(4, 5), twice(4));
    printf("%d %d\n", none(), through());
    printf("%d\n", pair(1, 2));
    printf("%d\n", pair(3, 4, 5));                      /* one argument too many: clang's warning, the call built */
    return 0;
}
