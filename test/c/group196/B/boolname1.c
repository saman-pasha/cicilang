/* the name of _Bool by the macro bool where a word is said (1.6.196) */
#include <stdbool.h>
#define NOTHING
int a(bool b) { return b == 3; }
#undef bool
int b(_Bool b) { return b == 3; }
#define bool int
int c(_Bool b) { return b == 3; }
#undef bool
#define bool _Bool
int d(_Bool b) { return b == 3; }
int e(_Bool b) { int x; x = 7;
  _Bool q = 2.5;
  return b == 3; }
#undef bool
const _Bool g = 2.5;
int main(void) { return 0; }
