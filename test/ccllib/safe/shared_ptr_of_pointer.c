/* <memory.pl>: a shared_ptr's object holds no pointer or owns what it points to, as a container's element (decision 2) (1.1.3, 1.6.143) */
#include <memory.pl>
int main(void) {
    shared_ptr<char *> p;
    return 0;
}
