/* refused: a conditional whose second arm is a block's local, used after the block -- of two arms that borrow, the one
   that can dangle first (1.6.153); the first arm, an outer local, was taken alone, and the program read a dead local */
#include <stdio.h>
int main(int argc, char **argv) {
    (void)argv;
    char y[8] = "outer";
    const char *p;
    {
        char x[8] = "local";
        p = argc > 5 ? y : x;
    }
    printf("%s\n", p);
    return 0;
}
