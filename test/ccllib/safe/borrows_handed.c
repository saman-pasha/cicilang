/* <vector.pl>: a vector of borrows handed to a function by its address after a source was freed (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
static void show(vector<const char *> *v) { printf("%s\n", (*v)[0]); }
int main(void) {
    char *s = strdup("gone");
    vector<const char *> v;
    push(v, s);
    free(s);
    show(&v);
    return 0;
}
