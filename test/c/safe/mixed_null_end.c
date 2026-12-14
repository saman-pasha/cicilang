/* a borrow given where the new memory's null test found none: the memory is lost on the other road (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    (void)argc;
    char *p = malloc(4);
    if (p == NULL) p = argv[0];
    return p == 0;
}
