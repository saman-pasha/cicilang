/* a borrow on one road, the two on another (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p;
    if (argc > 5) p = argv[0]; else p = argc > 3 ? argv[1] : malloc(4);
    return p != 0;
}
