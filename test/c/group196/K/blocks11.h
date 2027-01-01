#ifndef BLKH
#define BLKH
typedef int (^BI)(int);
static inline int callit(BI b) { return b(2); }
#endif
