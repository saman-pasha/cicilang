// GCC'S ALIAS OF A FUNCTION TEMPLATE'S INSTANCE (1.6.132; GCC's manual, Common Function Attributes, `alias'; Itanium 5.1.5.2; the
// record of 1.6.131): `alias("_Z5twiceIiET_S0_")' names `twice<int>' -- of one type parameter, of two, of a second instance
// of one template and of a namespace's template; an instance that the unit made before the alias, and one that it makes
// after it, in a linkage specification and outside one. It went on as written, and the lowering said `alias must point to a
// defined variable or function', where clang++ builds it
#include <cstdio>
template <class T> T twice(T x) { return x + x; }
template <class T, class U> T mix(T a, U b) { return a + (T)b; }
namespace q { template <class T> T half(T x) { return x / 2; } }
int use() { return twice(3) + (int)twice(2.5) + mix(1, 2.0) + q::half(8); }
extern "C" int c_twice(int) __attribute__((alias("_Z5twiceIiET_S0_")));
extern "C" double c_twiced(double) __attribute__((alias("_Z5twiceIdET_S0_")));
extern "C" int c_mix(int, double) __attribute__((alias("_Z3mixIidET_S0_T0_")));
extern "C" int c_half(int) __attribute__((alias("_ZN1q4halfIiEET_S1_")));
extern "C" long c_twicel(long) __attribute__((alias("_Z5twiceIlET_S0_")));
short s_twice(short) __attribute__((alias("_Z5twiceIsET_S0_")));
int late() { return (int)twice(100L) + twice((short)7); }
int main() {
    std::printf("%d %d %.1f %d %d\n", use(), c_twice(21), c_twiced(1.25), c_mix(4, 5.5), c_half(10));
    std::printf("%ld %d %d\n", c_twicel(5), s_twice(3), late());
    return 0;
}
