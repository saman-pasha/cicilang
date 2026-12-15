/* <vector.pl>: a vector of borrows moved whole into another, read after a source was freed: the borrows go with the value (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    char *s = strdup("gone");
    vector<const char *> v;
    push(v, s);
    vector<const char *> w = v;
    free(s);
    printf("%s\n", w[0]);
    return 0;
}
