// A CONST MEMBER FUNCTION OF A CLASS WITH A `mutable' OWNER MAY REPLACE IT (1.6.129): the caller's borrow of the field ends at
// the call, as at a call of a member function that is not const -- p would read the block that refill freed
#include <cstdlib>
struct B {
    mutable own int *cache;
    int n;
    void refill() const { free(cache); cache = (int *)malloc(sizeof(int)); if (cache) *cache = n; }
    ~B() { free(cache); }
};
int main() {
    B b{nullptr, 3};
    b.refill();
    int *p = b.cache;
    b.refill();
    return p ? *p : 1;
}
