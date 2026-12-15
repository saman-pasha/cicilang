/* <vector.pl>: a vector of borrows given a block's local in each pass of a loop: the next pass's push uses it after the last pass's local ended (1.6.153) */
#include <stdio.h>
#include <vector.pl>
int main(void) {
    vector<const char *> v;
    for (int i = 0; i < 2; i++) {
        char buf[8] = "pass";
        push(v, buf);
    }
    printf("%s\n", v[1]);
    return 0;
}
