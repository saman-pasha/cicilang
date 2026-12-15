/* <vector.pl>: a vector of borrows of the function's own local returned (1.6.153) */
#include <stdio.h>
#include <vector.pl>
static vector<const char *> names(void) {
    char buf[8] = "local";
    vector<const char *> v;
    push(v, buf);
    return v;
}
int main(void) {
    vector<const char *> v = names();
    printf("%zu\n", len(v));
    return 0;
}
