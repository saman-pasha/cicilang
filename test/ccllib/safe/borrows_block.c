/* <vector.pl>: a vector of borrows read after the block of one of its sources ended (1.6.153) */
#include <stdio.h>
#include <vector.pl>
int main(void) {
    vector<const char *> v;
    {
        char buf[8] = "inner";
        push(v, buf);
    }
    printf("%zu %s\n", len(v), v[0]);
    return 0;
}
