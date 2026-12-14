/* <pair.pl>: a pair's member holds no pointer or owns what it points to, as a container's element (CCLLIB.md's
   decision 2, 1.6.142): a pair of a borrow is refused where its type is written (0.301) */
#include <pair.pl>
int main(void) {
    int x = 1;
    pair<int *, int> p = {&x, 2};
    return p.second == 2 ? 0 : 1;
}
