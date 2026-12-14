/* a function that returns a pointer whose roads hold the two (1.6.139) */
#include <stdlib.h>
static char *pick(int c, char *b) {
    char *p = c ? b : malloc(4);
    return p;
}
int main(int argc, char **argv) { return pick(argc, argv[0]) != 0; }
