/* <vector.pl>: a vector returned after a block's local that it holds ended (1.6.153) */
#include <stdio.h>
#include <vector.pl>
static vector<const char *> names(void) {
    vector<const char *> v;
    push(v, "lit");
    {
        char buf[8] = "inner";
        push(v, buf);
    }
    return v;
}
int main(void) {
    vector<const char *> v = names();
    printf("%zu\n", len(v));
    return 0;
}
