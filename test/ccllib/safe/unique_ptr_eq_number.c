/* A UNIQUE_PTR IS COMPARED WITH A NULL POINTER (1.6.130), `p == NULL' and `p == nullptr': a number is none, and the
   relation is refused, as C++ refuses it */
#include <memory.pl>
int main(void) {
    unique_ptr<int> p = make_unique<int>(5);
    return p == 5;
}
