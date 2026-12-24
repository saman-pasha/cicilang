/* <memory.pl>: a unique_ptr's second argument is the name of the function that releases its object (1.6.214), no type (0.309) */
#include <memory.pl>
int main(void) {
    unique_ptr<int, int> p;
    return 0;
}
