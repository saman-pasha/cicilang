void *malloc(unsigned long);
static inline int leak(int n) { int *p = malloc(4); *p = n; return *p; }
static inline int *print(int *q) { return q; }
#define FWV 5
