// another project's header in the system's own directory, as <pcre2.h> stands in /usr/include, is read under the program's macros (1.6.196)
#define LIB_WIDTH 8
#define LIB_API static inline
#define LIB_IMPLEMENTATION
#define SMALL_N 7
#define LIB_SMALL (SMALL_N * 2)
#include <lib1.h>
#ifdef LIB_IMPLEMENTATION
#error the header undefines it
#endif
_Static_assert(lib_size == 14, "the program's");
int main(void) { return lib_get_8(3); }
