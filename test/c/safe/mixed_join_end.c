/* new memory on one road and a borrow on the other, joined after an if (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = malloc(4);
    if (argc > 5) { free(p); p = argv[0]; }
    return 0;
}
