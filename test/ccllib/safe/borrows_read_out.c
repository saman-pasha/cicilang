/* <map.pl>: a value read out of a map of borrows, used after its source was freed (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <map.pl>
int main(void) {
    char *s = strdup("gone");
    map<int, const char *> m;
    insert(m, 1, s);
    const char *p = at(m, 1);
    free(s);
    printf("%s\n", p);
    return 0;
}
