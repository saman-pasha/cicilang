/* refused: a pair whose member is an own pointer has no copy, as no owner has one: clone is no function of it
   (1.6.142) */
#include <stdlib.h>
#include <pair.pl>
int main(void) {
    pair<own char *, int> p = {malloc(4), 1};
    pair<own char *, int> q = clone(p);
    return q.second;
}
