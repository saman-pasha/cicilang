/* a pointer whose roads hold the two, given another value (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    (void)argv;
    char *p = argc > 5 ? "a" : malloc(4);
    p = "b";
    return p[0] == 0;
}
