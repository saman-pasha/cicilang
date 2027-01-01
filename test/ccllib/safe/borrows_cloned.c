/* <vector.pl>: a copy of a vector of borrows, made by clone, read after a source was freed: the copy holds the borrows too (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    char *s = strdup("gone");
    vector<const char *> v;
    push(v, s);
    vector<const char *> w = clone(v);
    free(s);
    printf("%s\n", w[0]);
    return 0;
}
