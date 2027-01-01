/* the pass after the nested label frees, and the default frees again */
#include <stdlib.h>
int f(int x) { char *p = malloc(3); if (!p) return 0; p[0] = 1;
  switch (x) { do { free(p); break; case 1: x--; } while (x); default: free(p); }
  return x; }
int main(void) { return f(1); }
