/* a pointer whose roads hold the two, handed to getline by its address, which may grow a borrow (1.6.139) */
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = argc > 5 ? argv[0] : malloc(4);
    size_t n = 0;
    getline(&p, &n, stdin);
    return 0;
}
