#include <stdarg.h>
typedef float f4 __attribute__((ext_vector_type(4)));
typedef int i4 __attribute__((ext_vector_type(4)));
typedef int v4 __attribute__((vector_size(16)));
typedef _Bool b4 __attribute__((ext_vector_type(4)));
struct big { long a[9]; };
int f(char *p) { __atomic_clear(p, 0); return __atomic_test_and_set(p, 5); }
int main(void) { return 0; }
