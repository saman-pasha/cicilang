/* a copy of a pointer whose roads hold the two is a borrow: its free is refused (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = argc > 5 ? argv[0] : malloc(4);
    char *q = p;
    free(q);
    return 0;
}
