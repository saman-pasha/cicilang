/* a borrow in an if's branch, new memory in its else (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p;
    if (argc > 5) p = argv[0]; else p = malloc(4);
    return p != 0;
}
