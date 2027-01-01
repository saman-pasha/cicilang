/* a pointer whose roads hold the two, tested for null (1.6.139) */
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = argc > 5 ? argv[0] : malloc(4);
    if (p == NULL) { puts("none"); }
    return 0;
}
