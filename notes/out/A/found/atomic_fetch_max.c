#include <stdarg.h>
typedef float f4 __attribute__((ext_vector_type(4)));
typedef int i4 __attribute__((ext_vector_type(4)));
typedef int v4 __attribute__((vector_size(16)));
typedef _Bool b4 __attribute__((ext_vector_type(4)));
struct big { long a[9]; };
int f(int *p) { return __atomic_fetch_max(p, 1, 0) + __atomic_max_fetch(p, 2, 5); }
int main(void) { return 0; }
