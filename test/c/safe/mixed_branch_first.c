/* the two on an if's road, a borrow in its else (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p;
    if (argc > 5) p = argc > 7 ? argv[1] : malloc(4); else p = argv[0];
    return p != 0;
}
