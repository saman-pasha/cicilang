/* <vector.pl>: a global vector of borrows handed a local's address (1.6.153) */
#include <stdio.h>
#include <vector.pl>
static vector<const char *> names;
static void add(void) {
    char buf[8] = "local";
    push(names, buf);
}
int main(void) {
    add();
    printf("%zu\n", len(names));
    return 0;
}
