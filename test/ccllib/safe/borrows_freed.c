/* <vector.pl>: a vector of borrows read after one of its sources was freed (1.6.153, the owner's decision of 2026-12-15) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    char *s = strdup("gone");
    vector<const char *> v;
    push(v, "kept"); push(v, s);
    free(s);
    printf("%s\n", front(v));
    return 0;
}
