/* a ccllib container of borrows asked its count after a source was freed: each use is a use of what it holds */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    char *s = strdup("gone");
    vector<const char *> v;
    push(v, "kept");
    push(v, s);
    free(s);
    printf("%zu\n", len(v));
    return 0;
}
