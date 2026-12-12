// NEW MEMORY IN A RECORD'S VALUE THAT IS STORED INTO NEW MEMORY HAS NO OWNER BEHIND IT (1.6.129): the member is a plain pointer,
// and nothing frees the inner block -- refused, beside the record of static pointers that builds (run/newstatics.cpp)
#include <cstdlib>
struct R { int k; int *p; };
int main() {
    R *r = new R{1, (int *)malloc(sizeof(int))};
    delete r;
    return 0;
}
