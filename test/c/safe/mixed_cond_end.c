/* a conditional of static storage and new memory, never freed (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    (void)argv;
    char *p = argc > 5 ? "a" : malloc(4);
    return p[0] == 0;
}
