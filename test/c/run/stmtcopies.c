// A STATEMENT EXPRESSION'S VALUE IS THE VALUE OF ITS LAST EXPRESSION, AS IT IS (1.6.128; the rule of whole copies, 1.6.126): a
// pointer that takes new memory out of a statement expression holds that memory's very pointer, so a copy of it gives
// the memory back, as a copy of malloc's result does. C++'s new-expression is such a block to the check
#include <stdio.h>
#include <stdlib.h>
int main(void) {
    char *p = ({ char *t = malloc(4); t; });
    if (!p) return 1;
    p[0] = 'a'; p[1] = 0;
    char *q = p;                          // a copy of the block's value
    puts(q);
    free(q);
    char *r = (char *)({ void *v = calloc(1, 4); v; });   // under a cast
    if (!r) return 1;
    char *s = r;
    printf("%d\n", s[0]);
    free(s);
    return 0;
}
