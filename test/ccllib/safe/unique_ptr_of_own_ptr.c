/* refused: a unique_ptr's object that owns is an instance's object -- of an own pointer, the pointee is the object
   (1.6.143) */
#include <stdlib.h>
#include <memory.pl>
int main(void) {
    unique_ptr<own char *> u;
    return u == 0;
}
