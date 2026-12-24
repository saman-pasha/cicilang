/* <memory.pl>: a unique_ptr's object is no array of a count, as C++ refuses one: unique_ptr<int[]> is an array's (0.309, 1.6.214) */
#include <memory.pl>
int main(void) {
    unique_ptr<int[3]> p;
    return 0;
}
