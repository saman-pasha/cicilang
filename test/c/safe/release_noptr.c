/* own(fn) of a function that takes no pointer, in a block (1.6.138) */
#include <stdio.h>
static int noptr(int x) { return x; }
int main(void) {
    own(noptr) FILE *local[2] = {0};
    local[0] = fopen("/dev/null", "r");
    return 0;
}
