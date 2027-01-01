/* a const object's value is its own file's: the next file of the command has an object of the name that is no constant (two_d.c) */
#include <stdio.h>
static const int K = 5;
enum { TWICE = 2 };
int count_d(void);
int main(void) {
    char a[K * TWICE];
    printf("%zu %d\n", sizeof a, count_d());
    return 0;
}
