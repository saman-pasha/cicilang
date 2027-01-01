/* <vector.pl>: a vector of a parameter's borrow returned with no tie of the result: the caller could not follow it (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
static vector<const char *> one(const char *a) {
    vector<const char *> v;
    push(v, a);
    return v;
}
int main(void) {
    char *s = strdup("gone");
    vector<const char *> w = one(s);
    free(s);
    printf("%s\n", w[0]);
    return 0;
}
