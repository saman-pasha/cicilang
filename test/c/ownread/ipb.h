#include <sys/types.h>
COMMON(int) fb(void);
static inline long cb(int x) { return (word)x + 2; }
