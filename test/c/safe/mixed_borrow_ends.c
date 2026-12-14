/* a pointer whose borrow ends while its other road holds new memory (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    (void)argv;
    char *p;
    {
        char buf[4] = "ab";
        p = argc > 5 ? buf : malloc(4);
    }
    return 0;
}
