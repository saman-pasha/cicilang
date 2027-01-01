/* the safe part follows the switch's jump to a nested label: the memory of the other roads leaks */
#include <stdlib.h>
int f(int x) { char *p = malloc(3);
  switch (x) { if (x > 9) { case 1: free(p); } }
  return x; }
int main(void) { return f(1); }
