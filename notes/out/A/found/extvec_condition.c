#include <stdarg.h>
typedef float f4 __attribute__((ext_vector_type(4)));
typedef int i4 __attribute__((ext_vector_type(4)));
typedef int v4 __attribute__((vector_size(16)));
typedef _Bool b4 __attribute__((ext_vector_type(4)));
struct big { long a[9]; };
f4 f(i4 c, f4 a, f4 b) { return c ? a : b; }
int main(void) { return 0; }
