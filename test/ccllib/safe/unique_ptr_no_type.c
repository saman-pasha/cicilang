/* <memory.pl>: a unique_ptr takes its object's type (0.309) */
#include <memory.pl>
int main(void) {
    unique_ptr<> p;
    return 0;
}
