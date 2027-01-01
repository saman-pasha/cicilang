/* the memory leaks on the road of a nested label alone */
#include <stdlib.h>
int f(int x) { char *p = malloc(3); if (!p) return 0;
  switch (x) { default: free(p); break;
    { case 1:
      return x; } }
  return 0; }
int main(void) { return f(1); }
