// built by cicilang++ beside statics_helper.cpp, which clang++ builds (1.6.150): the addresses of static member functions,
// one that this unit defines inline, one that the helper defines, compared with the helper's
#include <cstdio>
#include "statics.h"
int main() {
    int (*p)(int) = &T::tri; int (*q)(int) = T::quad; long (*w)(long) = &geo::U::twice;
    std::printf("%d %d %d %d %d %ld %d\n", p(2), T::tri(3), q(5), q == helper_ptr(), helper_ptr()(1), w(21), w == helper_twice());
    return 0;
}
