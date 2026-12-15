/* <vector.pl>: new memory handed to a vector of borrows, which frees nothing (1.6.153) */
#include <stdio.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    vector<const char *> v;
    push(v, strdup("leak"));
    printf("%zu\n", len(v));
    return 0;
}
