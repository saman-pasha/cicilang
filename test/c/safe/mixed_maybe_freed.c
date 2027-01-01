/* freed on one road, a borrow or new memory on the others: a read is a use after free there (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = malloc(4);
    if (argc > 5) free(p);
    else if (argc > 3) { free(p); p = argv[0]; }
    return p[0];
}
