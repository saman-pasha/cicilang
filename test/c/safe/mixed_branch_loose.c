/* the two on an if's road, new memory in its else (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p;
    if (argc > 5) p = argc > 7 ? argv[1] : malloc(4); else p = malloc(8);
    return p != 0;
}
