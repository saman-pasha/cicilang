/* <memory.pl>: a unique_ptr's object holds no pointer or owns what it points to, as a container's element (decision 2, 1.6.143)
   (0.309) */
#include <memory.pl>
int main(void) {
    unique_ptr<char *> p;
    return 0;
}
