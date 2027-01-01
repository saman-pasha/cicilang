// built by clang++: T::tri and geo::U::twice, and the addresses of T::quad and geo::U::twice (1.6.150)
#include "statics.h"
int T::tri(int k) { return k * 3; }
long geo::U::twice(long v) { return v * 2; }
int (*helper_ptr())(int) { return &T::quad; }
long (*helper_twice())(long) { return &geo::U::twice; }
