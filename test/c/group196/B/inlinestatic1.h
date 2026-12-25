inline int h1(int k) { static int n; return n += k; }
static inline int h2(int k) { static int n; return n += k; }
inline void h3(void) { static char b[4]; b[0] = 1; }
