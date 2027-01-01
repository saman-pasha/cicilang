/* GNU'S ATTRIBUTES OF A LABEL (1.6.167; GCC's manual, Label Attributes): each `__attribute__' after a label's colon is the
   label's, read and dropped -- before `;', before a statement, two of them, and a label at a block's end */
#include <stdio.h>
static int f(int n) {
    if (n > 3) goto out;
    n += 2;
out: __attribute__((unused));
    {
        if (n > 20) goto done;
done: __attribute__((unused)) __attribute__((hot))
        n++;
    }
again: __attribute__((unused)) ;
    if (n < 6) { n += 10; goto again; }
    return n;
}
static int g(int n) {
    switch (n) {
    case 1: n += 5; goto end;
    default: n -= 1;
    }
end: __attribute__((unused))
    return n * 2;
}
int main(void) { printf("%d %d %d %d\n", f(1), f(9), g(1), g(7)); return 0; }
