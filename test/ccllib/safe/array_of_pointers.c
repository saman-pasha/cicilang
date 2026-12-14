/* <array.pl>: an element that holds a pointer that it does not own is refused where the type is written, as a vector's
   is (0.275; CCLLIB.md's decision 2, 1.6.142) */
#include <array.pl>
int main(void) {
    array<const char *, 2> names;
    return (int)len(names);
}
