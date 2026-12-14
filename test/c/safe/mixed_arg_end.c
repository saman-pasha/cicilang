/* a conditional of an argument's borrow and new memory, never freed (1.6.139) */
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = argc > 5 ? argv[0] : malloc(8);
    return p != 0;
}
