/* <optional.pl>: an optional's value holds no pointer or owns what it points to, as a container's element
   (CCLLIB.md's decision 2, 1.6.142): an optional of a borrow is refused where its type is written (0.300) */
#include <optional.pl>
int main(void) {
    int x = 1;
    optional<int *> o = &x;
    return has_value(o) ? 0 : 1;
}
