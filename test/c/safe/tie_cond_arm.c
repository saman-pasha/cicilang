/* refused: a conditional of two parameters returned under a tie to one of them -- of two borrows that dangle alike,
   the one outside the result's tie (1.6.153); the first arm alone was taken, and b left with the result unseen */
#include <stdio.h>
static const char *pick(const char *a, const char *b, int c) tie a {
    const char *p = c ? a : b;
    return p;
}
int main(void) {
    printf("%s\n", pick("x", "y", 0));
    return 0;
}
