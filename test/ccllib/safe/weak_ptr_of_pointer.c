/* <memory.pl>: a weak_ptr's object holds no pointer or owns what it points to, as a shared_ptr's (decision 2) (1.1.5, 1.6.143) */
#include <memory.pl>
int main(void) {
    weak_ptr<char *> w;
    return 0;
}
