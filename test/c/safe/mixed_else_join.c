/* new memory kept on an if's road, a borrow given in its else (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = malloc(4);
    if (argc > 5) { p[0] = 1; } else { free(p); p = argv[0]; }
    return 0;
}
