/* refused (1.6.141): a vector of own pointers has no copy -- an own pointer has no clone, so clone makes no function
   of the instance */
#include <stdlib.h>
#include <vector.pl>
int main(void) {
    vector<own char *> v;
    push(v, malloc(4));
    vector<own char *> w = clone(v);
    return (int)len(w);
}
