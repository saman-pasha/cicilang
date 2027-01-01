// AN OWN MEMBER THAT IS NOT `mutable' IS NOT WRITTEN IN A CONST MEMBER FUNCTION (1.6.129; 0.272), beside a mutable one that is:
// refused in clang++'s words
#include <cstdlib>
struct B {
    mutable own int *cache;
    own int *data;
    int n;
    void bad() const { free(data); data = (int *)malloc(sizeof(int)); }
    ~B() { free(cache); free(data); }
};
int main() { B b{nullptr, nullptr, 3}; b.bad(); return 0; }
