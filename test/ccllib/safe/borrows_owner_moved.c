/* <vector.pl>: a vector of borrows read after its source, an owner, was moved into a callee that frees it (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
static void take(own char *p) { free(p); }
int main(void) {
    own char *s = strdup("gone");
    vector<const char *> v;
    push(v, s);
    take(s);
    printf("%s\n", v[0]);
    return 0;
}
