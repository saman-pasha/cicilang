/* a conditional of static storage and new memory, freed: the static storage may be there (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    (void)argv;
    char *p = argc > 5 ? "a" : malloc(4);
    free(p);
    return 0;
}
