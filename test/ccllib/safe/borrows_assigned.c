/* <vector.pl>: a vector of borrows assigned whole over another, read after a source was freed (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    char *s = strdup("gone");
    vector<const char *> v, w;
    push(v, s);
    w = v;
    free(s);
    printf("%s\n", w[0]);
    return 0;
}
