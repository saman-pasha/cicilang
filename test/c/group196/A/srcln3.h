#include <stdio.h>


static inline int cl(void) { return __builtin_LINE(); }
static inline int cc(void) { return     __builtin_COLUMN(); }
static inline const char *cf(void) { return __builtin_FILE(); }
static inline const char *cn(void) { return __builtin_FILE_NAME(); }
static inline const char *cu(void) { return __builtin_FUNCTION(); }
static inline const char *cF(void) { return __FILE__; }
#define WHERE() printf("%s:%d:%d %s\n", __builtin_FILE(), __builtin_LINE(), __LINE__, __builtin_FUNCTION())
static inline void w(void) {
  WHERE();
}
static int gl = __builtin_LINE();
struct sx { int a, b; } sx = { 1,
 __builtin_LINE() };
