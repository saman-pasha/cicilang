/* <tuple.pl>: a tuple's element holds no pointer or owns what it points to, as a container's element (CCLLIB.md's
   decision 2, 1.6.142): a tuple of a borrow is refused where its type is written (0.305) */
#include <tuple.pl>
int main(void) {
    int x = 1;
    tuple<int, int *> t = {1, &x};
    return get<0>(t) == 1 ? 0 : 1;
}
